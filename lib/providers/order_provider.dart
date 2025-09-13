import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

class OrderProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  // Cart state
  List<CartItem> _cartItems = [];
  double _cartTotal = 0.0;
  int _cartItemCount = 0;
  bool _isCartLoading = false;

  // Order state
  List<Order> _orders = [];
  List<Order> _filteredOrders = [];
  OrderStatus? _selectedOrderStatus;
  bool _isOrderLoading = false;
  String? _orderError;

  int get cartItemCount => _cartItemCount;
  // Getters
  List<CartItem> get cartItems => _cartItems;
  double get cartTotal => _cartTotal;
  List<Order> get filteredOrders => _filteredOrders;
  
  bool get isCartLoading => _isCartLoading;
  bool get isOrderLoading => _isOrderLoading;
  String? get orderError => _orderError;
  List<Order> get orders => _orders;
  OrderStatus? get selectedOrderStatus => _selectedOrderStatus;

  // Add item to cart
  Future<void> addToCart(Product product, {int quantity = 1}) async {
    try {
      final cartItem = CartItem.fromProduct(product, quantity);
      await _databaseHelper.addToCart(cartItem);
      await _loadCartItems();
    } catch (e) {
      _setOrderError('Failed to add item to cart: $e');
    }
  }

  // Clear cart
  Future<void> clearCart() async {
    try {
      await _databaseHelper.clearCart();
      await _loadCartItems();
    } catch (e) {
      _setOrderError('Failed to clear cart: $e');
    }
  }

  // Create order
  Future<int> createOrder({
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String shippingAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
    String? notes,
  }) async {
    if (_cartItems.isEmpty) {
      throw Exception('Cart is empty');
    }

    try {
      // Generate order number
      final orderNumber = 'ABI-${DateTime.now().millisecondsSinceEpoch}';
      
      // Calculate totals
      final subtotal = _cartTotal;
      final shippingCost = _calculateShippingCost();
      final tax = _calculateTax(subtotal);
      final total = subtotal + shippingCost + tax;

      // Create order items
      final orderItems = _cartItems.map((cartItem) => OrderItem(
        orderId: 0, // Will be set by database
        productId: cartItem.productId,
        productName: cartItem.productName,
        productImageUrl: cartItem.productImageUrl,
        unitPrice: cartItem.unitPrice,
        quantity: cartItem.quantity,
        totalPrice: cartItem.totalPrice,
      )).toList();

      // Create order
      final order = Order(
        orderNumber: orderNumber,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
        shippingAddress: shippingAddress,
        city: city,
        state: state,
        zipCode: zipCode,
        country: country,
        subtotal: subtotal,
        shippingCost: shippingCost,
        tax: tax,
        total: total,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
        items: orderItems,
        notes: notes,
      );

      // Save order to database
      final orderId = await _databaseHelper.createOrder(order);
      
      // Clear cart after successful order
      await clearCart();
      
      // Reload orders
      await _loadOrders();
      
      return orderId;
    } catch (e) {
      _setOrderError('Failed to create order: $e');
      rethrow;
    }
  }

  // Filter orders by status
  void filterOrdersByStatus(OrderStatus? status) {
    _selectedOrderStatus = status;
    _applyOrderFilters();
  }

  // Get cart item quantity for product
  int getCartItemQuantity(int productId) {
    final item = _cartItems.firstWhere(
      (item) => item.productId == productId,
      orElse: () => CartItem(
        productId: productId,
        productName: '',
        productImageUrl: '',
        unitPrice: 0.0,
        quantity: 0,
        category: '',
      ),
    );
    return item.quantity;
  }

  // Get order statistics
  Future<Map<String, dynamic>> getOrderStatistics() async {
    try {
      return await _databaseHelper.getOrderStatistics();
    } catch (e) {
      _setOrderError('Failed to load order statistics: $e');
      return {
        'totalOrders': 0,
        'totalRevenue': 0.0,
        'ordersByStatus': <String, int>{},
      };
    }
  }

  // ========== CART OPERATIONS ==========

  // Initialize cart
  Future<void> initializeCart() async {
    _setCartLoading(true);
    try {
      await _loadCartItems();
      _clearOrderError();
    } catch (e) {
      _setOrderError('Failed to load cart: $e');
    } finally {
      _setCartLoading(false);
    }
  }

  // ========== ORDER OPERATIONS ==========

  // Initialize orders
  Future<void> initializeOrders() async {
    _setOrderLoading(true);
    try {
      await _loadOrders();
      _clearOrderError();
    } catch (e) {
      _setOrderError('Failed to load orders: $e');
    } finally {
      _setOrderLoading(false);
    }
  }

  // Check if product is in cart
  bool isProductInCart(int productId) {
    return _cartItems.any((item) => item.productId == productId);
  }

  // Remove item from cart
  Future<void> removeFromCart(int productId) async {
    try {
      await _databaseHelper.removeFromCart(productId);
      await _loadCartItems();
    } catch (e) {
      _setOrderError('Failed to remove item from cart: $e');
    }
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int quantity) async {
    try {
      await _databaseHelper.updateCartItemQuantity(productId, quantity);
      await _loadCartItems();
    } catch (e) {
      _setOrderError('Failed to update cart item: $e');
    }
  }

  // Update order status (for admin)
  Future<void> updateOrderStatus(int orderId, OrderStatus status, {String? trackingNumber}) async {
    try {
      await _databaseHelper.updateOrderStatus(orderId, status, trackingNumber: trackingNumber);
      await _loadOrders();
    } catch (e) {
      _setOrderError('Failed to update order status: $e');
    }
  }

  // Apply order filters
  void _applyOrderFilters() {
    if (_selectedOrderStatus == null) {
      _filteredOrders = List.from(_orders);
    } else {
      _filteredOrders = _orders.where((order) => order.status == _selectedOrderStatus).toList();
    }
    notifyListeners();
  }

  // ========== CALCULATION METHODS ==========

  // Calculate shipping cost
  double _calculateShippingCost() {
    if (_cartTotal >= 100) {
      return 0.0; // Free shipping for orders over $100
    }
    return 9.99; // Standard shipping cost
  }

  // Calculate tax (8% tax rate)
  double _calculateTax(double subtotal) {
    return subtotal * 0.08;
  }

  void _clearOrderError() {
    _orderError = null;
    notifyListeners();
  }

  // Load cart items
  Future<void> _loadCartItems() async {
    _cartItems = await _databaseHelper.getCartItems();
    _cartTotal = await _databaseHelper.getCartTotal();
    _cartItemCount = await _databaseHelper.getCartItemCount();
    notifyListeners();
  }

  // Load orders
  Future<void> _loadOrders() async {
    _orders = await _databaseHelper.getAllOrders();
    _applyOrderFilters();
    notifyListeners();
  }

  // ========== HELPER METHODS ==========

  void _setCartLoading(bool loading) {
    _isCartLoading = loading;
    notifyListeners();
  }

  void _setOrderError(String error) {
    _orderError = error;
    notifyListeners();
  }

  void _setOrderLoading(bool loading) {
    _isOrderLoading = loading;
    notifyListeners();
  }
}
