import 'package:flutter/material.dart';
import '../data/models/order_model.dart';
import '../services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  String _error = '';

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchOrderById(String orderId) async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final data = await _orderService.getOrderDetails(orderId);
      _currentOrder = OrderModel.fromJson(data);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyOrders() async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final List<dynamic> data = await _orderService.getMyOrders();
      _orders = data.map((json) => OrderModel.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createOrder(String listingId, String address, int quantity, {bool isPrecheckOnly = false}) async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final data = await _orderService.createOrder(
        listingId: listingId,
        quantity: quantity,
        shippingAddress: address,
        isPrecheckOnly: isPrecheckOnly,
      );
      _currentOrder = OrderModel.fromJson(data);
      _orders.insert(0, _currentOrder!);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> confirmCompletion(String orderId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _orderService.completeOrder(orderId);
      await fetchOrderById(orderId);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitReview({required String orderId, required int rating, String? comment}) async {
    // Tạm thời chưa có API
  }

  dynamic get latestDispute => null;

  Future<void> raiseDispute({required String orderId, required String reason}) async {
    // Tạm thời chưa có API
  }
}
