import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

class WebDatabaseHelper {
  static const String _productsKey = 'abistores_products';
  static const String _cartKey = 'abistores_cart';
  static const String _ordersKey = 'abistores_orders';
  static const String _orderItemsKey = 'abistores_order_items';

  // ========== CART OPERATIONS ==========

  // Add item to cart
  Future<void> addToCart(CartItem cartItem) async {
    final cartItems = await getCartItems();
    final existingIndex = cartItems.indexWhere((item) => item.productId == cartItem.productId);
    
    if (existingIndex != -1) {
      cartItems[existingIndex] = cartItem;
    } else {
      cartItems.add(cartItem);
    }
    
    await _saveCartItems(cartItems);
  }

  // Clear all products
  Future<void> clearAllProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_productsKey);
  }

  // Clear entire cart
  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  // Close database (no-op for web)
  Future<void> close() async {
    // No-op for web
  }

  // ========== ORDER OPERATIONS ==========

  // Create new order
  Future<int> createOrder(Order order) async {
    final orders = await getAllOrders();
    final orderItems = await getAllOrderItems();
    
    // Generate new order ID
    final newOrderId = orders.isEmpty ? 1 : orders.map((o) => o.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    final orderWithId = order.copyWith(id: newOrderId);
    
    // Add order
    orders.add(orderWithId);
    await _saveOrders(orders);
    
    // Add order items
    for (final item in order.items) {
      final orderItemWithId = item.copyWith(id: orderItems.length + 1, orderId: newOrderId);
      orderItems.add(orderItemWithId);
    }
    await _saveOrderItems(orderItems);
    
    // Update product stock
    final products = await getAllProducts();
    for (final item in order.items) {
      final productIndex = products.indexWhere((p) => p.id == item.productId);
      if (productIndex != -1) {
        products[productIndex] = products[productIndex].copyWith(
          stock: products[productIndex].stock - item.quantity,
        );
      }
    }
    await _saveProducts(products);
    
    return newOrderId;
  }

  // Delete product
  Future<int> deleteProduct(int id) async {
    final products = await getAllProducts();
    products.removeWhere((product) => product.id == id);
    await _saveProducts(products);
    return 1;
  }

  // Get all categories
  Future<List<String>> getAllCategories() async {
    final products = await getAllProducts();
    final categories = products.map((product) => product.category).toSet().toList();
    categories.sort();
    return categories;
  }

  // Get all order items
  Future<List<OrderItem>> getAllOrderItems() async {
    final prefs = await SharedPreferences.getInstance();
    final orderItemsJson = prefs.getString(_orderItemsKey);
    
    if (orderItemsJson == null) {
      return [];
    }
    
    try {
      final List<dynamic> orderItemsList = jsonDecode(orderItemsJson);
      return orderItemsList.map((json) => OrderItem.fromMap(json)).toList();
    } catch (e) {
      print('Error parsing order items: $e');
      return [];
    }
  }

  // Get all orders
  Future<List<Order>> getAllOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString(_ordersKey);
    
    if (ordersJson == null) {
      return [];
    }
    
    try {
      final List<dynamic> ordersList = jsonDecode(ordersJson);
      final orders = ordersList.map((json) => Order.fromMap(json)).toList();
      
      // Load order items for each order
      for (int i = 0; i < orders.length; i++) {
        final orderItems = await getOrderItems(orders[i].id!);
        orders[i] = orders[i].copyWith(items: orderItems);
      }
      
      return orders;
    } catch (e) {
      print('Error parsing orders: $e');
      return [];
    }
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = prefs.getString(_productsKey);
    
    if (productsJson == null) {
      return [];
    }
    
    try {
      final List<dynamic> productsList = jsonDecode(productsJson);
      return productsList.map((json) => Product.fromMap(json)).toList();
    } catch (e) {
      print('Error parsing products: $e');
      return [];
    }
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    
    if (cartJson == null) {
      return 0;
    }
    
    try {
      final List<dynamic> cartList = jsonDecode(cartJson);
      final cartItems = cartList.map((json) => CartItem.fromMap(json)).toList();
      int count = 0;
      for (final item in cartItems) {
        count += item.quantity;
      }
      return count;
    } catch (e) {
      print('Error parsing cart for count: $e');
      return 0;
    }
  }

  // Get all cart items
  Future<List<CartItem>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    
    if (cartJson == null) {
      return [];
    }
    
    try {
      final List<dynamic> cartList = jsonDecode(cartJson);
      return cartList.map((json) => CartItem.fromMap(json)).toList();
    } catch (e) {
      print('Error parsing cart: $e');
      return [];
    }
  }

  // Get cart total
  Future<double> getCartTotal() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);
    
    if (cartJson == null) {
      return 0.0;
    }
    
    try {
      final List<dynamic> cartList = jsonDecode(cartJson);
      final cartItems = cartList.map((json) => CartItem.fromMap(json)).toList();
      double total = 0.0;
      for (final item in cartItems) {
        total += item.totalPrice;
      }
      return total;
    } catch (e) {
      print('Error parsing cart for total: $e');
      return 0.0;
    }
  }

  // Get order by ID
  Future<Order?> getOrderById(int orderId) async {
    final orders = await getAllOrders();
    try {
      return orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // Get order items
  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final allOrderItems = await getAllOrderItems();
    return allOrderItems.where((item) => item.orderId == orderId).toList();
  }

  // Get orders by status
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async {
    final orders = await getAllOrders();
    return orders.where((order) => order.status == status).toList();
  }

  // Get order statistics
  Future<Map<String, dynamic>> getOrderStatistics() async {
    final orders = await getAllOrders();
    
    final totalOrders = orders.length;
    final totalRevenue = orders
        .where((order) => order.status != OrderStatus.cancelled)
        .fold(0.0, (sum, order) => sum + order.total);
    
    final ordersByStatus = <String, int>{};
    for (final order in orders) {
      ordersByStatus[order.status.name] = (ordersByStatus[order.status.name] ?? 0) + 1;
    }
    
    return {
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
      'ordersByStatus': ordersByStatus,
    };
  }

  // Get product by ID
  Future<Product?> getProductById(int id) async {
    final products = await getAllProducts();
    try {
      return products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    final products = await getAllProducts();
    return products.where((product) => product.category == category).toList();
  }

  // Insert a new product
  Future<int> insertProduct(Product product) async {
    final products = await getAllProducts();
    
    // Generate new ID
    final newId = products.isEmpty ? 1 : products.map((p) => p.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    final productWithId = product.copyWith(id: newId);
    
    products.add(productWithId);
    await _saveProducts(products);
    return newId;
  }

  // Remove item from cart
  Future<void> removeFromCart(int productId) async {
    final cartItems = await getCartItems();
    cartItems.removeWhere((item) => item.productId == productId);
    await _saveCartItems(cartItems);
  }

  // Search products by name or description
  Future<List<Product>> searchProducts(String query) async {
    final products = await getAllProducts();
    return products.where((product) {
      return product.name.toLowerCase().contains(query.toLowerCase()) ||
             product.description.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
    } else {
      final cartItems = await getCartItems();
      final index = cartItems.indexWhere((item) => item.productId == productId);
      
      if (index != -1) {
        cartItems[index] = cartItems[index].copyWith(quantity: quantity);
        await _saveCartItems(cartItems);
      }
    }
  }

  // Update order status
  Future<void> updateOrderStatus(int orderId, OrderStatus status, {String? trackingNumber}) async {
    final orders = await getAllOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    
    if (index != -1) {
      orders[index] = orders[index].copyWith(
        status: status,
        updatedAt: DateTime.now(),
        trackingNumber: trackingNumber,
      );
      await _saveOrders(orders);
    }
  }

  // Update product
  Future<int> updateProduct(Product product) async {
    final products = await getAllProducts();
    final index = products.indexWhere((p) => p.id == product.id);
    
    if (index != -1) {
      products[index] = product;
      await _saveProducts(products);
      return 1;
    }
    return 0;
  }

  // Save cart items to SharedPreferences
  Future<void> _saveCartItems(List<CartItem> cartItems) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = jsonEncode(cartItems.map((item) => item.toMap()).toList());
    await prefs.setString(_cartKey, cartJson);
  }

  // Save order items to SharedPreferences
  Future<void> _saveOrderItems(List<OrderItem> orderItems) async {
    final prefs = await SharedPreferences.getInstance();
    final orderItemsJson = jsonEncode(orderItems.map((item) => item.toMap()).toList());
    await prefs.setString(_orderItemsKey, orderItemsJson);
  }

  // Save orders to SharedPreferences
  Future<void> _saveOrders(List<Order> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = jsonEncode(orders.map((order) => order.toMap()).toList());
    await prefs.setString(_ordersKey, ordersJson);
  }

  // ========== HELPER METHODS ==========

  // Save products to SharedPreferences
  Future<void> _saveProducts(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final productsJson = jsonEncode(products.map((product) => product.toMap()).toList());
    await prefs.setString(_productsKey, productsJson);
  }
}
