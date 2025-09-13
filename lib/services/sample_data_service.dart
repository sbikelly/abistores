import '../database/database_helper.dart';
import '../models/product.dart';

class SampleDataService {
  static final DatabaseHelper _databaseHelper = DatabaseHelper();

  static Future<void> clearAllData() async {
    await _databaseHelper.clearAllProducts();
  }

  static Future<void> populateSampleData() async {
    try {
      // Check if data already exists
      final existingProducts = await _databaseHelper.getAllProducts();
      if (existingProducts.isNotEmpty) {
        return; // Data already exists
      }
    } catch (e) {
      print('Error checking existing products: $e');
      // Continue with population even if check fails
    }

    final sampleProducts = [
      Product(
        name: 'iPhone 15 Pro',
        description: 'The latest iPhone with titanium design, A17 Pro chip, and advanced camera system. Features a 6.1-inch Super Retina XDR display and all-day battery life.',
        price: 999.99,
        category: 'Electronics',
        imageUrl: 'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400',
        stock: 25,
        rating: 4.8,
        reviewCount: 1247,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Product(
        name: 'Samsung Galaxy S24 Ultra',
        description: 'Premium Android smartphone with S Pen, 200MP camera, and Snapdragon 8 Gen 3 processor. Perfect for productivity and photography enthusiasts.',
        price: 1199.99,
        category: 'Electronics',
        imageUrl: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400',
        stock: 18,
        rating: 4.7,
        reviewCount: 892,
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Product(
        name: 'MacBook Pro 16"',
        description: 'Powerful laptop with M3 Pro chip, 16GB RAM, and 512GB SSD. Ideal for professionals, developers, and creative work.',
        price: 2499.99,
        category: 'Electronics',
        imageUrl: 'https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=400',
        stock: 12,
        rating: 4.9,
        reviewCount: 567,
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Product(
        name: 'Nike Air Max 270',
        description: 'Comfortable running shoes with Max Air cushioning and breathable mesh upper. Perfect for daily wear and light exercise.',
        price: 150.00,
        category: 'Fashion',
        imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
        stock: 45,
        rating: 4.5,
        reviewCount: 2341,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Product(
        name: 'Adidas Ultraboost 22',
        description: 'High-performance running shoes with Boost midsole technology and Primeknit upper for maximum comfort and energy return.',
        price: 180.00,
        category: 'Fashion',
        imageUrl: 'https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=400',
        stock: 32,
        rating: 4.6,
        reviewCount: 1876,
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      Product(
        name: 'Levi\'s 501 Original Jeans',
        description: 'Classic straight-fit jeans made from 100% cotton denim. Timeless style that never goes out of fashion.',
        price: 89.99,
        category: 'Fashion',
        imageUrl: 'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?w=400',
        stock: 67,
        rating: 4.4,
        reviewCount: 3421,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
      Product(
        name: 'KitchenAid Stand Mixer',
        description: 'Professional-grade stand mixer with 5-quart bowl capacity. Perfect for baking enthusiasts and home cooks.',
        price: 329.99,
        category: 'Home & Kitchen',
        imageUrl: 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=400',
        stock: 15,
        rating: 4.8,
        reviewCount: 1234,
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Product(
        name: 'Instant Pot Duo 7-in-1',
        description: 'Multi-functional electric pressure cooker that replaces 7 kitchen appliances. Cooks food up to 70% faster.',
        price: 99.99,
        category: 'Home & Kitchen',
        imageUrl: 'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=400',
        stock: 28,
        rating: 4.7,
        reviewCount: 2156,
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Product(
        name: 'Dyson V15 Detect Vacuum',
        description: 'Cordless vacuum cleaner with laser dust detection and powerful suction. Reveals microscopic dust for thorough cleaning.',
        price: 649.99,
        category: 'Home & Kitchen',
        imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
        stock: 8,
        rating: 4.9,
        reviewCount: 789,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Product(
        name: 'The Great Gatsby',
        description: 'Classic American novel by F. Scott Fitzgerald. A tale of the fabulously wealthy Jay Gatsby and his love for Daisy Buchanan.',
        price: 12.99,
        category: 'Books',
        imageUrl: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=400',
        stock: 156,
        rating: 4.6,
        reviewCount: 4567,
        createdAt: DateTime.now().subtract(const Duration(days: 35)),
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      Product(
        name: 'To Kill a Mockingbird',
        description: 'Harper Lee\'s masterpiece about racial injustice and childhood innocence in the American South during the 1930s.',
        price: 14.99,
        category: 'Books',
        imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
        stock: 89,
        rating: 4.8,
        reviewCount: 3892,
        createdAt: DateTime.now().subtract(const Duration(days: 32)),
        updatedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Product(
        name: '1984 by George Orwell',
        description: 'Dystopian social science fiction novel about totalitarian control and surveillance. A timeless warning about the dangers of authoritarianism.',
        price: 13.99,
        category: 'Books',
        imageUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400',
        stock: 124,
        rating: 4.7,
        reviewCount: 5234,
        createdAt: DateTime.now().subtract(const Duration(days: 28)),
        updatedAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];

    // Insert all sample products
    try {
      for (final product in sampleProducts) {
        await _databaseHelper.insertProduct(product);
      }
      print('Sample data populated successfully');
    } catch (e) {
      print('Error populating sample data: $e');
    }
  }
}
