import 'package:flutter/material.dart';

import '../data/models/order_model.dart';

/// UI preview stub — no backend calls.
class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  String _error = '';

  List<OrderModel> get orders => _orders;
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchOrderById(String orderId) async {
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMyOrders() async {
    _isLoading = false;
    notifyListeners();
  }

  Future<void> createOrder(
    String listingId,
    String address,
    int quantity, {
    bool isPrecheckOnly = false,
  }) async {
    _isLoading = false;
    notifyListeners();
  }

  Future<void> confirmCompletion(String orderId) async {
    _isLoading = false;
    notifyListeners();
  }

  Future<void> submitReview({
    required String orderId,
    required int rating,
    String? comment,
  }) async {}

  dynamic get latestDispute => null;

  Future<void> raiseDispute({
    required String orderId,
    required String reason,
  }) async {}
}
