import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/auth_gate_view.dart';
import '../auth/auth_navigation.dart';
import 'ai_scan_eligibility.dart';

/// Đếm AI theo đơn: pick video → Cloudinary → start-ai → poll đến DONE.
/// Nút mẻ mới bị khóa khi còn proof PENDING (tránh race job_{orderId}.json).
class AiOrderCountScreen extends StatefulWidget {
  const AiOrderCountScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<AiOrderCountScreen> createState() => _AiOrderCountScreenState();
}

class _AiOrderCountScreenState extends State<AiOrderCountScreen> {
  final _picker = ImagePicker();
  Timer? _pollTimer;
  bool _uploading = false;
  bool _starting = false;
  String? _statusMessage;
  String? _pickedPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<OrderProvider>().fetchOrderById(widget.orderId);
    if (!mounted) return;
    final order = context.read<OrderProvider>().currentOrder;
    final userId = context.read<AuthProvider>().currentUser?.id ?? '';
    if (order != null &&
        hasPendingProofForRole(order, proofRoleForUser(order, userId))) {
      _startPolling();
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!mounted) return;
      try {
        await context.read<OrderProvider>().fetchOrderById(widget.orderId);
      } catch (_) {
        return;
      }
      if (!mounted) return;
      final order = context.read<OrderProvider>().currentOrder;
      if (order == null) return;
      final userId = context.read<AuthProvider>().currentUser?.id ?? '';
      final role = proofRoleForUser(order, userId);
      if (!hasPendingProofForRole(order, role)) {
        _pollTimer?.cancel();
        _pollTimer = null;
        final latest = proofsForRole(order, role).isNotEmpty
            ? proofsForRole(order, role).last
            : null;
        setState(() {
          if (latest?.status == 'FAILED') {
            _statusMessage =
                'Mẻ thất bại: ${latest!.errorMessage.isNotEmpty ? latest.errorMessage : 'AI không xử lý được video'}';
          } else if (latest?.status == 'SUCCESS') {
            _statusMessage =
                'Mẻ "${latest!.batchName}" xong — đếm được ${latest.aiFishCount} con.';
          } else {
            _statusMessage = 'Đã cập nhật kết quả AI.';
          }
        });
      } else {
        setState(() {
          _statusMessage = 'Đang chờ AI đếm mẻ hiện tại...';
        });
      }
    });
  }

  /// Khóa nút khi đang upload/start hoặc còn mẻ PENDING.
  bool _canStartNewBatch(OrderModel? order, String userId) {
    if (order == null || _uploading || _starting) return false;
    if (_pollTimer != null) return false;
    final role = proofRoleForUser(order, userId);
    if (hasPendingProofForRole(order, role)) return false;
    return true;
  }

  Future<void> _pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    setState(() {
      _pickedPath = file.path;
      _statusMessage = 'Đã chọn video — bấm bắt đầu quét mẻ.';
    });
  }

  Future<void> _startBatch() async {
    final auth = context.read<AuthProvider>();
    final orders = context.read<OrderProvider>();
    final order = orders.currentOrder;
    final userId = auth.currentUser?.id ?? '';
    if (!_canStartNewBatch(order, userId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đợi mẻ hiện tại hoàn tất (DONE) trước khi bắt đầu mẻ mới.',
          ),
        ),
      );
      return;
    }
    if (_pickedPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn video mẻ cá trước')),
      );
      return;
    }

    final role = proofRoleForUser(order!, userId);
    final remaining = remainingQuantity(order, role);
    final batchCount = successfulProofsForRole(order, role).length;
    final batchName = 'Mẻ ${batchCount + 1}';

    setState(() {
      _uploading = true;
      _statusMessage = 'Đang tải video lên Cloudinary...';
    });

    try {
      final upload = await orders.uploadAiVideo(File(_pickedPath!));
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _starting = true;
        _statusMessage = 'Đã upload — đang gửi AI đếm...';
      });

      await orders.startAiAnalysis(
        orderId: widget.orderId,
        videoUrl: upload.videoUrl,
        videoPublicId: upload.videoPublicId,
        batchName: batchName,
        expectedQuantity: remaining > 0 ? remaining : null,
      );
      if (!mounted) return;
      setState(() {
        _starting = false;
        _pickedPath = null;
        _statusMessage = 'Đã gửi mẻ "$batchName" — chờ callback AI...';
      });
      _startPolling();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _starting = false;
        _statusMessage = 'Lỗi: $e';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: const AppTopBar.subPage(
          title: 'Đếm AI theo đơn',
          centerTitle: true,
        ),
        body: AuthGateView(
          reason: LoginReasons.ai,
          from: AppRoutes.aiScanOrderPath(widget.orderId),
          title: 'Đăng nhập để quét AI',
        ),
      );
    }

    final orders = context.watch<OrderProvider>();
    final order = orders.currentOrder;
    final userId = auth.currentUser?.id ?? '';
    final loadingDetail = orders.isLoading && order?.id != widget.orderId;
    final canStart = _canStartNewBatch(
      order?.id == widget.orderId ? order : null,
      userId,
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Đếm AI theo đơn',
        centerTitle: true,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(AppRoutes.aiScanOrders);
          }
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!canStart && order?.id == widget.orderId)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    hasPendingProofForRole(
                              order!,
                              proofRoleForUser(order, userId),
                            ) ||
                            _pollTimer != null
                        ? 'Đang chờ AI hoàn tất mẻ hiện tại — không thể gửi mẻ mới.'
                        : (_uploading || _starting
                            ? 'Đang xử lý...'
                            : 'Chọn video rồi bắt đầu quét mẻ.'),
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              AppButton(
                label: _uploading
                    ? 'Đang upload...'
                    : _starting
                        ? 'Đang gửi AI...'
                        : 'Bắt đầu quét mẻ mới',
                leadingIcon: Icons.play_circle_outline,
                onPressed: canStart && _pickedPath != null ? _startBatch : null,
              ),
            ],
          ),
        ),
      ),
      body: loadingDetail && order == null
          ? const Center(child: CircularProgressIndicator())
          : order == null || order.id != widget.orderId
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          orders.error.isNotEmpty
                              ? orders.error
                              : 'Không tìm thấy đơn hàng',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(label: 'Tải lại', onPressed: _refresh),
                      ],
                    ),
                  ),
                )
              : _buildContent(order, userId, canStart),
    );
  }

  Widget _buildContent(OrderModel order, String userId, bool canStart) {
    final role = proofRoleForUser(order, userId);
    final roleProofs = proofsForRole(order, role);
    final successProofs = successfulProofsForRole(order, role);
    final counted = role == 'SELLER'
        ? (order.sellerAiTotalCount > 0
            ? order.sellerAiTotalCount
            : sumSuccessfulCounts(order, role))
        : (order.buyerAiTotalCount > 0
            ? order.buyerAiTotalCount
            : sumSuccessfulCounts(order, role));
    final expected = expectedQuantity(order);
    final remaining = remainingQuantity(order, role);
    final pending = hasPendingProofForRole(order, role);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.xl,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderFaint),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.listingTitle.isNotEmpty
                    ? order.listingTitle
                    : 'Đơn AquaTrade',
                style: AppTypography.itemTitle.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                'Vai trò: ${role == 'SELLER' ? 'Người bán' : 'Người mua'}',
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tổng AI: $counted / $expected con',
                style: AppTypography.heading.copyWith(fontSize: 20),
              ),
              Text(
                'Còn lại ước tính: $remaining · Đã có ${successProofs.length} mẻ thành công',
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              if (pending) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Đang đếm mẻ...',
                      style: AppTypography.chip
                          .copyWith(color: AppColors.onPrimaryDeep),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (_statusMessage != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            _statusMessage!,
            style: AppTypography.body.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          'VIDEO MẺ MỚI',
          style: AppTypography.chip.copyWith(
            letterSpacing: 0.8,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderFaint),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _pickedPath != null
                    ? 'Đã chọn: ${_pickedPath!.split(Platform.pathSeparator).last}'
                    : 'Chưa chọn video',
                style: AppTypography.body.copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Chọn video từ thư viện',
                variant: AppButtonVariant.secondary,
                leadingIcon: Icons.video_library_outlined,
                onPressed: canStart ? _pickVideo : null,
                height: 48,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'CÁC MẺ ĐÃ GHI NHẬN',
          style: AppTypography.chip.copyWith(
            letterSpacing: 0.8,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (roleProofs.isEmpty)
          Text(
            'Chưa có mẻ nào. Chọn video và bắt đầu quét.',
            style: AppTypography.body.copyWith(
              color: AppColors.textMuted,
              fontStyle: FontStyle.italic,
            ),
          )
        else
          ...roleProofs.reversed.map((p) {
            final color = switch (p.status) {
              'SUCCESS' => AppColors.onPrimaryDeep,
              'FAILED' => Colors.red.shade700,
              _ => AppColors.textSecondary,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.borderFaint),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.batchName.isNotEmpty
                                ? p.batchName
                                : 'Mẻ ${p.batchIndex}',
                            style: AppTypography.itemTitle
                                .copyWith(fontSize: 14),
                          ),
                          Text(
                            p.status == 'SUCCESS'
                                ? '${p.aiFishCount} con'
                                : (p.status == 'FAILED'
                                    ? (p.errorMessage.isNotEmpty
                                        ? p.errorMessage
                                        : 'Thất bại')
                                    : 'Đang xử lý...'),
                            style: AppTypography.caption.copyWith(color: color),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      p.status,
                      style: AppTypography.chip.copyWith(color: color),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
