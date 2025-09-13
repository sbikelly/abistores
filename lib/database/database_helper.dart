import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'web_database_helper.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  late final WebDatabaseHelper _webHelper = WebDatabaseHelper();

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // ========== CART OPERATIONS ==========

  // Add item to cart
  Future<void> addToCart(CartItem cartItem) async {
    if (kIsWeb) {
      return await _webHelper.addToCart(cartItem);
    }
    final db = await database;
    
    // Check if item already exists in cart
    final existingItems = await db.query(
      'cart',
      where: 'product_id = ?',
      whereArgs: [cartItem.productId],
    );
    
    if (existingItems.isNotEmpty) {
      // Update quantity
      await db.update(
        'cart',
        {'quantity': cartItem.quantity},
        where: 'product_id = ?',
        whereArgs: [cartItem.productId],
      );
    } else {
      // Insert new item
      await db.insert('cart', cartItem.toMap());
    }
  }

  // Clear all products
  Future<void> clearAllProducts() async {
    if (kIsWeb) {
      return await _webHelper.clearAllProducts();
    }
    final db = await database;
    await db.delete('products');
  }

  // Clear entire cart
  Future<void> clearCart() async {
    if (kIsWeb) {
      return await _webHelper.clearCart();
    }
    final db = await database;
    await db.delete('cart');
  }

  // Close database
  Future<void> close() async {
    if (kIsWeb) {
      return await _webHelper.close();
    }
    final db = await database;
    await db.close();
  }

  // ========== ORDER OPERATIONS ==========

  // Create new order
  Future<int> createOrder(Order order) async {
    if (kIsWeb) {
      return await _webHelper.createOrder(order);
    }
    final db = await database;
    
    // Start transaction
    await db.transaction((txn) async {
      // Insert order
      final orderId = await txn.insert('orders', order.toMap());
      
      // Insert order items
      for (final item in order.items) {
        await txn.insert('order_items', {
          ...item.toMap(),
          'order_id': orderId,
        });
      }
      
      // Update product stock
      for (final item in order.items) {
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [item.quantity, item.productId],
        );
      }
    });
    
    return order.id ?? 0;
  }

  // Delete product
  Future<int> deleteProduct(int id) async {
    if (kIsWeb) {
      return await _webHelper.deleteProduct(id);
    }
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get all categories
  Future<List<String>> getAllCategories() async {
    if (kIsWeb) {
      return await _webHelper.getAllCategories();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT DISTINCT category FROM products ORDER BY category',
    );
    return maps.map((map) => map['category'] as String).toList();
  }

  // Get all orders
  Future<List<Order>> getAllOrders() async {
    if (kIsWeb) {
      return await _webHelper.getAllOrders();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      orderBy: 'created_at DESC',
    );
    
    final orders = <Order>[];
    for (final map in maps) {
      final order = Order.fromMap(map);
      final items = await getOrderItems(order.id!);
      orders.add(order.copyWith(items: items));
    }
    
    return orders;
  }

  // Get all products
  Future<List<Product>> getAllProducts() async {
    if (kIsWeb) {
      return await _webHelper.getAllProducts();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    if (kIsWeb) {
      return await _webHelper.getCartItemCount();
    }
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(quantity) as count FROM cart',
    );
    return result.first['count'] as int? ?? 0;
  }

  // Get all cart items
  Future<List<CartItem>> getCartItems() async {
    if (kIsWeb) {
      return await _webHelper.getCartItems();
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('cart');
    return List.generate(maps.length, (i) => CartItem.fromMap(maps[i]));
  }

  // Get cart total
  Future<double> getCartTotal() async {
    if (kIsWeb) {
      return await _webHelper.getCartTotal();
    }
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(unit_price * quantity) as total FROM cart',
    );
    return result.first['total'] as double? ?? 0.0;
  }

  // Get order by ID
  Future<Order?> getOrderById(int orderId) async {
    if (kIsWeb) {
      return await _webHelper.getOrderById(orderId);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [orderId],
    );
    
    if (maps.isNotEmpty) {
      final order = Order.fromMap(maps.first);
      final items = await getOrderItems(orderId);
      return order.copyWith(items: items);
    }
    
    return null;
  }

  // Get order items
  Future<List<OrderItem>> getOrderItems(int orderId) async {
    if (kIsWeb) {
      return await _webHelper.getOrderItems(orderId);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return List.generate(maps.length, (i) => OrderItem.fromMap(maps[i]));
  }

  // Get orders by status
  Future<List<Order>> getOrdersByStatus(OrderStatus status) async {
    if (kIsWeb) {
      return await _webHelper.getOrdersByStatus(status);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [status.name],
      orderBy: 'created_at DESC',
    );
    
    final orders = <Order>[];
    for (final map in maps) {
      final order = Order.fromMap(map);
      final items = await getOrderItems(order.id!);
      orders.add(order.copyWith(items: items));
    }
    
    return orders;
  }

  // Get order statistics
  Future<Map<String, dynamic>> getOrderStatistics() async {
    if (kIsWeb) {
      return await _webHelper.getOrderStatistics();
    }
    final db = await database;
    
    // Total orders
    final totalOrdersResult = await db.rawQuery('SELECT COUNT(*) as count FROM orders');
    final totalOrders = totalOrdersResult.first['count'] as int;
    
    // Total revenue
    final totalRevenueResult = await db.rawQuery('SELECT SUM(total) as total FROM orders WHERE status != ?', ['cancelled']);
    final totalRevenue = totalRevenueResult.first['total'] as double? ?? 0.0;
    
    // Orders by status
    final statusResult = await db.rawQuery('''
      SELECT status, COUNT(*) as count 
      FROM orders 
      GROUP BY status
    ''');
    
    final ordersByStatus = <String, int>{};
    for (final row in statusResult) {
      ordersByStatus[row['status'] as String] = row['count'] as int;
    }
    
    return {
      'totalOrders': totalOrders,
      'totalRevenue': totalRevenue,
      'ordersByStatus': ordersByStatus,
    };
  }

  // Get product by ID
  Future<Product?> getProductById(int id) async {
    if (kIsWeb) {
      return await _webHelper.getProductById(id);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  // Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    if (kIsWeb) {
      return await _webHelper.getProductsByCategory(category);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // Insert a new product
  Future<int> insertProduct(Product product) async {
    if (kIsWeb) {
      return await _webHelper.insertProduct(product);
    }
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  // Remove item from cart
  Future<void> removeFromCart(int productId) async {
    if (kIsWeb) {
      return await _webHelper.removeFromCart(productId);
    }
    final db = await database;
    await db.delete(
      'cart',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  // Search products by name or description
  Future<List<Product>> searchProducts(String query) async {
    if (kIsWeb) {
      return await _webHelper.searchProducts(query);
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'name LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int quantity) async {
    if (kIsWeb) {
      return await _webHelper.updateCartItemQuantity(productId, quantity);
    }
    final db = await database;
    
    if (quantity <= 0) {
      await removeFromCart(productId);
    } else {
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'product_id = ?',
        whereArgs: [productId],
      );
    }
  }

  // Update order status
  Future<void> updateOrderStatus(int orderId, OrderStatus status, {String? trackingNumber}) async {
    if (kIsWeb) {
      return await _webHelper.updateOrderStatus(orderId, status, trackingNumber: trackingNumber);
    }
    final db = await database;
    await db.update(
      'orders',
      {
        'status': status.name,
        'updated_at': DateTime.now().toIso8601String(),
        if (trackingNumber != null) 'tracking_number': trackingNumber,
      },
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // Update product
  Future<int> updateProduct(Product product) async {
    if (kIsWeb) {
      return await _webHelper.updateProduct(product);
    }
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'abistores.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create products table
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        image_url TEXT NOT NULL,
        stock INTEGER NOT NULL,
        rating REAL NOT NULL,
        review_count INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create cart table
    await db.execute('''
      CREATE TABLE cart(
        product_id INTEGER PRIMARY KEY,
        product_name TEXT NOT NULL,
        product_image_url TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        category TEXT NOT NULL
      )
    ''');

    // Create orders table
    await db.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_number TEXT NOT NULL UNIQUE,
        customer_name TEXT NOT NULL,
        customer_email TEXT NOT NULL,
        customer_phone TEXT NOT NULL,
        shipping_address TEXT NOT NULL,
        city TEXT NOT NULL,
        state TEXT NOT NULL,
        zip_code TEXT NOT NULL,
        country TEXT NOT NULL,
        subtotal REAL NOT NULL,
        shipping_cost REAL NOT NULL,
        tax REAL NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        notes TEXT,
        tracking_number TEXT
      )
    ''');

    // Create order_items table
    await db.execute('''
      CREATE TABLE order_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        product_image_url TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        total_price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better performance
    await db.execute('CREATE INDEX idx_products_category ON products(category)');
    await db.execute('CREATE INDEX idx_products_name ON products(name)');
    await db.execute('CREATE INDEX idx_orders_status ON orders(status)');
    await db.execute('CREATE INDEX idx_orders_created_at ON orders(created_at)');
    await db.execute('CREATE INDEX idx_order_items_order_id ON order_items(order_id)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add new tables for version 2
      await db.execute('''
        CREATE TABLE cart(
          product_id INTEGER PRIMARY KEY,
          product_name TEXT NOT NULL,
          product_image_url TEXT NOT NULL,
          unit_price REAL NOT NULL,
          quantity INTEGER NOT NULL,
          category TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE orders(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_number TEXT NOT NULL UNIQUE,
          customer_name TEXT NOT NULL,
          customer_email TEXT NOT NULL,
          customer_phone TEXT NOT NULL,
          shipping_address TEXT NOT NULL,
          city TEXT NOT NULL,
          state TEXT NOT NULL,
          zip_code TEXT NOT NULL,
          country TEXT NOT NULL,
          subtotal REAL NOT NULL,
          shipping_cost REAL NOT NULL,
          tax REAL NOT NULL,
          total REAL NOT NULL,
          status TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT,
          notes TEXT,
          tracking_number TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE order_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          order_id INTEGER NOT NULL,
          product_id INTEGER NOT NULL,
          product_name TEXT NOT NULL,
          product_image_url TEXT NOT NULL,
          unit_price REAL NOT NULL,
          quantity INTEGER NOT NULL,
          total_price REAL NOT NULL,
          FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
        )
      ''');

      // Create indexes
      await db.execute('CREATE INDEX idx_orders_status ON orders(status)');
      await db.execute('CREATE INDEX idx_orders_created_at ON orders(created_at)');
      await db.execute('CREATE INDEX idx_order_items_order_id ON order_items(order_id)');
    }
  }
}
