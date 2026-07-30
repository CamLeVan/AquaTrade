import 'package:flutter/material.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/listing_model.dart';
import '../data/repositories/cart_repository.dart';

class CartProvider with ChangeNotifier {
  final CartRepository _repo;
  List<CartItemModel> _items = [];
  bool _isLoading = false;

  CartProvider(this._repo) {
    loadCart();
  }

  List<CartItemModel> get items => _items;
  bool get isLoading => _isLoading;

  int get totalItemCount => _items.length;
  
  int get selectedItemCount => _items.where((e) => e.isSelected).length;

  List<CartItemModel> get selectedItems => _items.where((e) => e.isSelected).toList();

  int get selectTotalPrice => _items.where((e) => e.isSelected).fold<double>(0.0, (sum, item) => sum + (item.listing.pricePerFish * item.quantity)).toInt();
  int get totalShipFee => selectedItemCount > 0 ? 50000 : 0;
  int get grandTotal => totalAmount.toInt();

  Future<void> clearSelected() async {
    _items.removeWhere((e) => e.isSelected);
    await _repo.saveCartItems(_items);
    notifyListeners();
  }

  bool get isAllSelected => _items.isNotEmpty && _items.every((e) => e.isSelected);

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _repo.getCartItems();
      bool needSave = false;
      for (var item in _items) {
        if (item.quantity < 1) {
          item.quantity = 1;
          needSave = true;
        }
      }
      if (needSave) {
        await _repo.saveCartItems(_items);
      }
    } catch (e) {
      _items = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(ListingModel listing, int quantity) async {
    final maxAvailable = listing.availableQuantity > 0 
        ? listing.availableQuantity 
        : (listing.estimatedQuantity > 0 ? listing.estimatedQuantity : 999999);

    final existingIndex = _items.indexWhere((item) => item.listing.id == listing.id);
    if (existingIndex != -1) {
      final newQty = _items[existingIndex].quantity + quantity;
      _items[existingIndex].quantity = newQty > maxAvailable ? maxAvailable : newQty;
    } else {
      _items.add(CartItemModel(
        listing: listing,
        quantity: quantity > maxAvailable ? maxAvailable : quantity,
      ));
    }
    await _repo.saveCartItems(_items);
    notifyListeners();
  }

  Future<void> removeFromCart(String listingId) async {
    _items.removeWhere((item) => item.listing.id == listingId);
    await _repo.saveCartItems(_items);
    notifyListeners();
  }

  Future<void> updateQuantity(String listingId, int newQuantity) async {
    final index = _items.indexWhere((item) => item.listing.id == listingId);
    if (index != -1) {
      final listing = _items[index].listing;
      final maxAvailable = listing.availableQuantity > 0 
          ? listing.availableQuantity 
          : (listing.estimatedQuantity > 0 ? listing.estimatedQuantity : 999999);
      _items[index].quantity = newQuantity < 1 
          ? 1 
          : (newQuantity > maxAvailable ? maxAvailable : newQuantity);
      await _repo.saveCartItems(_items);
      notifyListeners();
    }
  }

  Future<void> toggleSelection(String listingId) async {
    final index = _items.indexWhere((item) => item.listing.id == listingId);
    if (index != -1) {
      _items[index].isSelected = !_items[index].isSelected;
      await _repo.saveCartItems(_items);
      notifyListeners();
    }
  }

  Future<void> toggleAll(bool selected) async {
    for (var item in _items) {
      item.isSelected = selected;
    }
    await _repo.saveCartItems(_items);
    notifyListeners();
  }

  double get totalAmount {
    if (selectedItemCount == 0) return 0.0;
    double itemsSubtotal = 0.0;
    for (var item in _items) {
      if (item.isSelected) {
        itemsSubtotal += item.listing.pricePerFish * item.quantity;
      }
    }
    return itemsSubtotal + totalShipFee + 25000.0;
  }

  Map<String, List<CartItemModel>> get itemsBySeller {
    final Map<String, List<CartItemModel>> groups = {};
    for (var item in _items) {
      final seller = item.listing.sellerName;
      if (!groups.containsKey(seller)) {
        groups[seller] = [];
      }
      groups[seller]!.add(item);
    }
    return groups;
  }

  Future<void> removePurchasedItems(List<String> listingIds) async {
    _items.removeWhere((item) => listingIds.contains(item.listing.id));
    await _repo.saveCartItems(_items);
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    await _repo.clearCart();
    notifyListeners();
  }
}
