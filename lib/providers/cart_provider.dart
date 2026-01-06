import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';

class OrderSummary {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime createdAt;
  final String status;
  final String paymentMethod;
  final String customerName;
  final String customerPhone;
  final String customerAddress;

  OrderSummary({
    required this.id,
    required this.items,
    required this.total,
    required this.createdAt,
    required this.status,
    required this.paymentMethod,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  final List<OrderSummary> _orders = [];

  List<CartItem> get items => _items;
  List<OrderSummary> get orders => _orders;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  void addItem(CartItem item) {
    final existingIndex = _items.indexWhere((i) => i.product.id == item.product.id);
    if (existingIndex >= 0) {
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + item.quantity,
      );
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(quantity: quantity);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void addOrderFromCart(
    String paymentMethod, {
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    String? orderId,
  }) {
    if (_items.isEmpty) return;
    _addOrder(
      items: List<CartItem>.from(_items),
      total: totalPrice,
      paymentMethod: paymentMethod,
      customerName: customerName ?? '',
      customerPhone: customerPhone ?? '',
      customerAddress: customerAddress ?? '',
      orderId: orderId,
    );
  }

  void addOrderDirect({
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    String status = 'Đang chờ duyệt',
    String? orderId,
  }) {
    _addOrder(
      items: items,
      total: total,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
      status: status,
      orderId: orderId,
    );
  }

  void _addOrder({
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String customerName,
    required String customerPhone,
    required String customerAddress,
    String status = 'Đang chờ duyệt',
    String? orderId,
  }) {
    final now = DateTime.now();
    final id = orderId ?? '#DH-${now.millisecondsSinceEpoch}';
    final order = OrderSummary(
      id: id,
      items: items,
      total: total,
      createdAt: now,
      status: status,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
    );
    _orders.insert(0, order);
    notifyListeners();
  }
}

