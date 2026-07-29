import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/listing_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/app_top_bar.dart';

/// Form đăng sản phẩm — field khớp BE `ListingDto.CreateListingRequest`
/// và mock web `AquaFront/.../Postings.jsx`.
/// Preview: submit → snackbar (chưa POST cho đến khi có auth seller).
class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _species = TextEditingController();
  final _province = TextEditingController();
  final _qty = TextEditingController();
  final _sizeMin = TextEditingController();
  final _sizeMax = TextEditingController();
  final _price = TextEditingController();

  ListingCategory _category = ListingCategory.CA;
  Uint8List? _imageBytes;
  bool _submitting = false;

  static const _categories = <(ListingCategory, String)>[
    (ListingCategory.CA, 'Cá giống'),
    (ListingCategory.TOM, 'Tôm giống'),
    (ListingCategory.CUA, 'Cua, Ghẹ'),
    (ListingCategory.KHAC, 'Khác'),
  ];

  static const _qtyChips = [10, 50, 100, 500, 1000];

  @override
  void dispose() {
    _title.dispose();
    _species.dispose();
    _province.dispose();
    _qty.dispose();
    _sizeMin.dispose();
    _sizeMax.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _imageBytes = bytes);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Đã chuẩn bị tin đăng (UI). Nối POST /listings khi có đăng nhập Seller.',
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.subPage(title: 'Đăng sản phẩm'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 61 + AppSpacing.lg,
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.xl,
          ),
          children: [
            _header(),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _imagePicker(),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: 'Tiêu đề bài đăng',
                    hint: 'Ví dụ: Cá Tra Xuất Khẩu Loại 1',
                    controller: _title,
                    validator: _required,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _categoryField(),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Chủng loại',
                    hint: 'Tên loài cá/tôm',
                    controller: _species,
                    validator: _required,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Tỉnh thành',
                    hint: 'Nơi bán',
                    controller: _province,
                    validator: _required,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Số lượng ước tính (con)',
                    hint: 'Ví dụ: 5000',
                    controller: _qty,
                    keyboardType: TextInputType.number,
                    validator: _requiredPositiveInt,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _qtyQuickAdd(),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Kích thước Min (cm)',
                          hint: '0.5',
                          controller: _sizeMin,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _requiredPositiveNum,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          label: 'Kích thước Max (cm)',
                          hint: '1.5',
                          controller: _sizeMax,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: _requiredPositiveNum,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Giá mỗi con (₫)',
                    hint: 'Ví dụ: 1200',
                    controller: _price,
                    keyboardType: TextInputType.number,
                    validator: _requiredPositiveNum,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _submitting ? 'Đang xử lý...' : 'Đăng bài ngay',
              leadingIcon: _submitting ? Icons.sync : Icons.cloud_upload,
              uppercase: true,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'ĐĂNG TIN MỚI',
            style: AppTypography.sectionTitle.copyWith(fontSize: 14),
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'AI ACTIVE',
          style: AppTypography.chip.copyWith(
            fontSize: 10,
            letterSpacing: 1.2,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _imagePicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
        ),
        clipBehavior: Clip.antiAlias,
        child: _imageBytes == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo,
                      size: 36, color: AppColors.primary),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'NHẤN ĐỂ TẢI ẢNH SẢN PHẨM',
                    style: AppTypography.chip.copyWith(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'thumbnailUrl — AI nhận diện sau (mock)',
                    style: AppTypography.caption.copyWith(fontSize: 10),
                  ),
                ],
              )
            : Image.memory(_imageBytes!, fit: BoxFit.cover),
      ),
    );
  }

  Widget _categoryField() {
    final labelStyle = AppTypography.chip.copyWith(
      fontSize: 11,
      letterSpacing: 1.1,
      height: 16.5 / 11,
      color: AppColors.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('DANH MỤC', style: labelStyle),
        const SizedBox(height: AppSpacing.xs),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ListingCategory>(
              value: _category,
              isExpanded: true,
              style: AppTypography.body.copyWith(
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
              items: [
                for (final c in _categories)
                  DropdownMenuItem(value: c.$1, child: Text(c.$2)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _qtyQuickAdd() {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final amt in _qtyChips)
          GestureDetector(
            onTap: () {
              final current = int.tryParse(_qty.text) ?? 0;
              setState(() => _qty.text = '${current + amt}');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.segmentTrack,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Text(
                '+$amt',
                style: AppTypography.chip.copyWith(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Bắt buộc' : null;

  String? _requiredPositiveInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Bắt buộc';
    final n = int.tryParse(v.trim());
    if (n == null || n <= 0) return 'Nhập số nguyên > 0';
    return null;
  }

  String? _requiredPositiveNum(String? v) {
    if (v == null || v.trim().isEmpty) return 'Bắt buộc';
    final n = double.tryParse(v.trim());
    if (n == null || n <= 0) return 'Nhập số > 0';
    return null;
  }
}
