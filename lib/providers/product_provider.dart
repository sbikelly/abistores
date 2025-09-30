import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/product.dart';
import '../services/gemini_service.dart';

class ProductProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final GeminiService _geminiService = GeminiService();

  List<Product> _products = [];
  List<String> _categories = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _isLoading = false;
  String? _error;

  List<String> get categories => _categories;
  String? get error => _error;
  List<Product> get filteredProducts => _filteredProducts;
  bool get isLoading => _isLoading;
  // Getters
  List<Product> get products => _products;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Clear category filter
  void clearCategoryFilter() {
    _selectedCategory = '';
    _applyFilters();
  }

  // Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  // Generate personalized welcome message from AI
  Future<String> generateWelcomeMessage() async {
    try {
      print('📱 ProductProvider: Generating AI welcome message');
      final response = await _geminiService.generateWelcomeMessage();
      print('📱 ProductProvider: Generated welcome message: $response');
      return response;
    } catch (e, stackTrace) {
      print('💥 ProductProvider Welcome Error: $e');
      print('📚 ProductProvider Stack trace: $stackTrace');
      // Return a fallback message if AI generation fails
      return 'Hi there! I\'m Abi, your AI assistant for AbiStores. I can help you with product questions, order tracking, technical issues, and more. How can I assist you today?';
    }
  }

  // Get product by ID
  Future<Product?> getProductById(int id) async {
    try {
      return await _databaseHelper.getProductById(id);
    } catch (e) {
      _setError('Failed to get product: $e');
      return null;
    }
  }

  // Get product recommendations
  Future<List<Product>> getProductRecommendations(String category) async {
    try {
      return await _geminiService.getProductRecommendations(category);
    } catch (e) {
      return [];
    }
  }

  // Initialize and load data
  Future<void> initialize() async {
    await loadProducts();
    await loadCategories();
  }

  // Load all categories
  Future<void> loadCategories() async {
    try {
      _categories = await _databaseHelper.getAllCategories();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load categories: $e');
    }
  }

  // Load all products
  Future<void> loadProducts() async {
    _setLoading(true);
    try {
      _products = await _databaseHelper.getAllProducts();
      _applyFilters();
      _clearError();
    } catch (e) {
      _setError('Failed to load products: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Refresh data
  Future<void> refresh() async {
    await loadProducts();
    await loadCategories();
  }

  // Search products
  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    _setLoading(true);
    try {
      if (query.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = await _databaseHelper.searchProducts(query);
      }
      _clearError();
    } catch (e) {
      _setError('Search failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Search products for chatbot
  Future<List<Product>> searchProductsForChat(String query) async {
    try {
      return await _geminiService.searchProductsForQuery(query);
    } catch (e) {
      return [];
    }
  }

  // Send message to chatbot using enhanced Gemini service
  Future<String> sendChatMessage(String message) async {
    try {
      print('📱 ProductProvider: Sending message to enhanced Gemini: $message');
      final response = await _geminiService.sendEnhancedMessage(message);
      print('📱 ProductProvider: Received enhanced response: $response');
      return response;
    } catch (e, stackTrace) {
      print('💥 ProductProvider Error: $e');
      print('📚 ProductProvider Stack trace: $stackTrace');
      return 'I apologize, but I\'m having trouble processing your request right now. Please try again or contact our support team at +234-800-123-4567.';
    }
  }

  // Apply current filters
  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      bool matchesCategory = _selectedCategory.isEmpty || 
                            product.category == _selectedCategory;
      bool matchesSearch = _searchQuery.isEmpty || 
                          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          product.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
