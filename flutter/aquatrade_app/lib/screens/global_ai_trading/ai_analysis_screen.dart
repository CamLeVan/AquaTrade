import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/network/dio_client.dart';
import '../../services/websocket_service.dart';
import 'screen_scaffold.dart';

class AiAnalysisScreen extends StatefulWidget {
  final String orderId;
  const AiAnalysisScreen({super.key, required this.orderId});

  @override
  State<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends State<AiAnalysisScreen> {
  final WebsocketService _wsService = WebsocketService();
  Timer? _pollingTimer;

  bool _isAnalyzing = true;
  int _currentFishCount = 0;
  double _biomass = 0.0;
  String _healthStatus = 'Đang phân tích...';
  String _message = 'AI đang quét hình ảnh';

  // Chứa kết quả hoàn tất
  Map<String, dynamic>? _finalProofData;

  @override
  void initState() {
    super.initState();
    _startAiProcess();
  }

  void _startAiProcess() async {
    // 1. Gọi Core Backend để bắt đầu (có thể provider đã gọi trước khi đẩy sang màn này, ở đây gọi phụ trợ nếu cần)
    // 2. Kết nối WebSocket
    _wsService.onAiAnalysisComplete = (data) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _finalProofData = data;
          _message = 'Phân tích hoàn tất!';
        });
      }
      _pollingTimer?.cancel();
    };
    
    _wsService.connect();
    // Đợi connect xong đăng ký topic (có thể delay 1s)
    Future.delayed(const Duration(seconds: 1), () {
      _wsService.subscribeToOrder(widget.orderId);
    });

    // 3. Polling AI Service mỗi 1 giây
    _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      if (!_isAnalyzing) {
        timer.cancel();
        return;
      }
      try {
        final response = await DioClient.aiDio.get('/ai/v1/jobs/status/${widget.orderId}');
        if (response.statusCode == 200) {
          final data = response.data;
          setState(() {
            _currentFishCount = data['count'] ?? _currentFishCount;
            _biomass = (data['biomass'] as num?)?.toDouble() ?? _biomass;
            _healthStatus = data['health_status'] ?? _healthStatus;
            _message = data['message'] ?? _message;
          });
        }
      } catch (e) {
        print('Polling error: $e');
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _wsService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return ScreenScaffold(
      title: 'Digital Proof - AI Analysis',
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _isAnalyzing ? _buildAnalyzingView(primaryColor) : _buildCompletedView(primaryColor),
        ),
      ),
    );
  }

  Widget _buildAnalyzingView(Color primaryColor) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                strokeWidth: 8,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_currentFishCount',
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: primaryColor),
                ),
                const Text('cá được đếm', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 48),
        Text(
          _message,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        _buildMetricRow('Sinh khối (Biomass)', '${_biomass} kg'),
        const SizedBox(height: 8),
        _buildMetricRow('Tình trạng', _healthStatus),
      ],
    );
  }

  Widget _buildCompletedView(Color primaryColor) {
    final aiFishCount = _finalProofData?['aiFishCount'] ?? _currentFishCount;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.check_circle, color: Colors.green, size: 80),
        const SizedBox(height: 24),
        const Text(
          'Phân Tích Hoàn Tất',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              _buildMetricRow('Tổng số lượng', '$aiFishCount con'),
              const SizedBox(height: 8),
              _buildMetricRow('Mã Proof Hash', _finalProofData?['proofHash'] ?? 'N/A', isHash: true),
            ],
          ),
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text('Xác nhận & Quay lại', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value, {bool isHash = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 16)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isHash ? 12 : 16,
              color: isHash ? Colors.blue : Colors.black87,
            ),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
