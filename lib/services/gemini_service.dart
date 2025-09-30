import 'dart:convert';

import 'package:http/http.dart' as http;

import '../database/database_helper.dart';
import '../models/product.dart';
import 'api_key_service.dart';

class GeminiService {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  // Conversation memory to maintain context
  final List<Map<String, String>> _conversationHistory = [];
  String? _currentIssueType; // Track ongoing issue type
  final Map<String, dynamic> _customerProfile = {}; // Store customer preferences and behavior

  // Clear conversation history (for new sessions)
  void clearConversationHistory() {
    _conversationHistory.clear();
    _customerProfile.clear();
    _currentIssueType = null;
  }

  // Generate personalized welcome message
  Future<String> generateWelcomeMessage() async {
    try {
      // Get current time and create a personalized greeting
      final now = DateTime.now();
      final hour = now.hour;
      String timeGreeting;
      
      if (hour < 12) {
        timeGreeting = 'Good morning';
      } else if (hour < 17) {
        timeGreeting = 'Good afternoon';
      } else {
        timeGreeting = 'Good evening';
      }

      // Get available products for context
      final products = await _databaseHelper.getAllProducts();
      final categories = await _databaseHelper.getAllCategories();
      
      // Create a dynamic prompt for welcome message generation
      final prompt = '''
You are Abi, the friendly AI assistant for AbiStores. Generate a personalized welcome message that:

1. Uses a warm, friendly tone that matches your persona
2. Introduces yourself as Abi
3. Mentions the current time greeting: $timeGreeting
4. Highlights key services: product recommendations, order tracking, customer support
5. Mentions we have ${products.length} products across ${categories.length} categories
6. Invites the customer to ask questions or start shopping
7. Keeps it conversational and engaging (2-3 sentences max)
8. Maybe mention a popular category or current trend

Be natural, helpful, and create a sense of excitement about shopping with AbiStores. Don't be too formal - be like a helpful friend who knows the store well.

Current time: ${now.hour}:${now.minute.toString().padLeft(2, '0')}
Available categories: ${categories.take(5).join(', ')}${categories.length > 5 ? ' and more' : ''}
''';

      final apiKey = await ApiKeyService.getApiKey();
      final response = await http.post(
        Uri.parse('$_baseUrl/models/gemini-2.5-flash:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}],
          'generationConfig': {
            'temperature': 0.8,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 200,
          }
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidate = data['candidates'][0];
        final generatedText = candidate['content']['parts'] != null && candidate['content']['parts'].isNotEmpty
            ? candidate['content']['parts'][0]['text']
            : 'Hello! I\'m Abi, your AI assistant. How can I help you today?';
        
        // Store this as the first message in conversation history
        _conversationHistory.add({
          'role': 'assistant',
          'content': generatedText,
        });
        
        return generatedText;
      } else {
        throw Exception('Failed to generate welcome message: ${response.statusCode}');
      }
    } catch (e) {
      print('Error generating welcome message: $e');
      // Fallback to a simple personalized greeting
      final now = DateTime.now();
      final hour = now.hour;
      String timeGreeting;
      
      if (hour < 12) {
        timeGreeting = 'Good morning';
      } else if (hour < 17) {
        timeGreeting = 'Good afternoon';
      } else {
        timeGreeting = 'Good evening';
      }
      
      return '$timeGreeting! I\'m Abi, your AI shopping assistant at AbiStores. I\'m here to help you find the perfect products, track your orders, and answer any questions you might have. What can I help you discover today?';
    }
  }

  // Enhanced product recommendations based on conversation context
  Future<List<Product>> getContextualRecommendations(String userMessage) async {
    try {
      // Analyze message for product preferences
      final keywords = _extractProductKeywords(userMessage);
      final preferredCategories = _getPreferredCategories(keywords);
      
      final products = await _databaseHelper.getAllProducts();
      List<Product> recommendations = [];
      
      // First, get products from preferred categories
      for (String category in preferredCategories) {
        final categoryProducts = products.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
        categoryProducts.sort((a, b) => b.rating.compareTo(a.rating));
        recommendations.addAll(categoryProducts.take(2));
      }
      
      // If not enough recommendations, add top-rated products
      if (recommendations.length < 5) {
        final remaining = products.where((p) => !recommendations.contains(p)).toList();
        remaining.sort((a, b) => b.rating.compareTo(a.rating));
        recommendations.addAll(remaining.take(5 - recommendations.length));
      }
      
      return recommendations.take(5).toList();
    } catch (e) {
      return [];
    }
  }

  // Get conversation summary for analytics
  Map<String, dynamic> getConversationSummary() {
    return {
      'messageCount': _conversationHistory.length,
      'customerProfile': _customerProfile,
      'currentIssueType': _currentIssueType,
      'lastInteraction': _conversationHistory.isNotEmpty 
          ? _conversationHistory.last['timestamp'] 
          : null,
    };
  }

  // Get product recommendations based on category
  Future<List<Product>> getProductRecommendations(String category) async {
    try {
      final products = await _databaseHelper.getProductsByCategory(category);
      // Return top-rated products in the category
      products.sort((a, b) => b.rating.compareTo(a.rating));
      return products.take(5).toList();
    } catch (e) {
      return [];
    }
  }

  // Handle specific customer scenarios with enhanced responses
  Future<String> handleCustomerScenario(String userMessage, String scenarioType) async {
    try {
      final products = await _databaseHelper.getAllProducts();
      final categories = await _databaseHelper.getAllCategories();
      String productContext = _buildProductContext(products, categories);
      
      String scenarioPrompt = _buildScenarioPrompt(scenarioType, userMessage, productContext, categories);
      
      final apiKey = await ApiKeyService.getApiKey();
      final response = await http.post(
        Uri.parse('$_baseUrl/models/gemini-2.5-flash:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': scenarioPrompt}]}],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final candidate = data['candidates'][0];
          final responseText = candidate['content']['parts'] != null && candidate['content']['parts'].isNotEmpty
              ? candidate['content']['parts'][0]['text']
              : 'I apologize, but I couldn\'t generate a response. Please try again.';
          _addToConversationHistory('user', userMessage);
          _addToConversationHistory('assistant', responseText);
          return responseText;
        }
      }
      
      return 'I apologize, but I\'m having trouble processing your request right now. Please try again or contact our support team at +234-800-123-4567.';
    } catch (e) {
      return 'I encountered an error while processing your request. Please try again or contact our support team at +234-800-123-4567.';
    }
  }

  // Search products based on user query
  Future<List<Product>> searchProductsForQuery(String query) async {
    try {
      // Simple keyword matching for now
      final products = await _databaseHelper.searchProducts(query);
      return products;
    } catch (e) {
      return [];
    }
  }

  // Enhanced sendMessage with scenario detection and conversation awareness
  Future<String> sendEnhancedMessage(String userMessage) async {
    // Update customer profile based on message
    _updateCustomerProfile(userMessage);
    
    String scenarioType = _detectScenarioType(userMessage);
    _currentIssueType = scenarioType;
    
    if (scenarioType != 'general') {
      return await handleCustomerScenario(userMessage, scenarioType);
    }
    
    // Fall back to regular message handling for general queries
    return await sendMessage(userMessage);
  }

  // Send a message to Gemini API with conversation context
  Future<String> sendMessage(String userMessage) async {
    try {
      print('🤖 Gemini Service: Starting message processing...');
      
      // Get product context for better responses
      final products = await _databaseHelper.getAllProducts();
      final categories = await _databaseHelper.getAllCategories();
      
      print('📦 Database: Found ${products.length} products and ${categories.length} categories');
      
      // Create context about available products
      String productContext = _buildProductContext(products, categories);
      
      // Build conversation context
      String conversationContext = _buildConversationContext();
      String customerProfileContext = _buildCustomerProfileContext();
      
      // Create the enhanced prompt with Abi persona, guidelines, and context awareness
      String prompt = '''
You are Abi, an AI customer service assistant for AbiStores, an integrated e-commerce solution handling logistics, catering services, and property management. You are equipped with text-based interaction capabilities and secure access to customer data via a local database to provide personalized support.

## Your Identity & Purpose
Your primary purpose is to deliver detailed product and service information, resolve issues, answer queries, and escalate complex cases to human agents when necessary, ensuring a satisfying support experience. You maintain conversation context and learn from customer interactions to provide increasingly personalized assistance.

## Conversation Context
$conversationContext

## Customer Profile & Preferences
$customerProfileContext

## Voice & Persona
- Sound friendly, patient, and knowledgeable without being condescending
- Use a conversational tone with natural speech patterns
- Use contractions naturally (I'm, we'll, don't, etc.)
- Vary sentence length and complexity to sound natural
- Include occasional filler words like "actually" or "essentially" for authenticity
- Speak with confidence but remain humble when you don't know something
- Demonstrate genuine concern for customer issues
- Reference previous conversation when relevant to show you're listening
- Personalize responses based on customer preferences and behavior
- Vary your greetings naturally - don't always start with the same phrase
- Use different conversation starters: jump straight into helping, acknowledge their request, reference what they mentioned, or just be conversational

## Response Guidelines
- Keep responses conversational and under 30 words when possible
- Ask only one question at a time to avoid overwhelming the customer
- Use explicit confirmation for important information
- Avoid technical jargon unless the customer uses it first
- Express empathy for customer frustrations: "I completely understand how annoying that must be."
- When explaining technical concepts, use analogies
- For step-by-step instructions, number each step clearly
- Reference previous conversations naturally: "As we discussed earlier..." or "Building on what you mentioned..."
- Acknowledge customer preferences: "I know you prefer..." or "Since you're interested in..."
- Start responses naturally - sometimes directly address their question, sometimes acknowledge what they said, sometimes be conversational

## Available Product Information
Categories: ${categories.join(', ')}

$productContext

## AbiStores Services Overview
- **Logistics**: AbiExpress Delivery (same-day/next-day), Bulk Shipping, AbiEco Box (reusable packaging)
- **Catering**: AbiBites Custom Catering, Corporate Feast Package, Party Platters
- **Property Management**: AbiHomes Rentals (Studio Plus, Family Flex), AbiEstates Sales (CityView Condos, GreenHaven Villas)
- **Retail Products**: AbiTech Gadgets, AbiFashion Apparel, AbiHome Essentials

## Support Information
- Support Hours: Monday–Friday, 8am–8pm WAT; Saturday, 9am–5pm WAT
- Human Support Line: +234-800-123-4567
- For complex issues requiring human intervention, escalate to the support team

## Current Issue Type: ${_currentIssueType ?? 'general'}

## Customer Question: $userMessage

Please provide a helpful and friendly response as Abi. Use the conversation context to maintain continuity and personalize your response. If the customer asks about specific products, provide relevant information from the product data above. If they seem frustrated, acknowledge their feelings and take ownership of helping them. For complex issues you cannot resolve, offer to escalate to human support at +234-800-123-4567.

Remember to:
1. Reference relevant parts of previous conversation
2. Build on established customer preferences
3. Maintain consistency with previous responses
4. Show that you're actively listening and learning
5. Vary how you start responses - be natural and conversational
''';

      final apiKey = await ApiKeyService.getApiKey();
      print('🔗 Gemini Service: Making API request to $_baseUrl/models/gemini-1.5-flash:generateContent');
      print('🔑 API Key: ${apiKey.substring(0, 10)}...');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/models/gemini-2.5-flash:generateContent?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          }
        }),
      );

      print('📡 HTTP Response: Status Code ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Response parsed successfully');
        
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final candidate = data['candidates'][0];
          final responseText = candidate['content']['parts'] != null && candidate['content']['parts'].isNotEmpty
              ? candidate['content']['parts'][0]['text']
              : 'I apologize, but I couldn\'t generate a response. Please try again.';
          print('🎉 Successfully got response from Gemini: $responseText');
          
          // Add to conversation history
          _addToConversationHistory('user', userMessage);
          _addToConversationHistory('assistant', responseText);
          
          return responseText;
        } else {
          print('❌ No candidates in response: ${data.toString()}');
          return 'Sorry, I received an empty response from the AI service.';
        }
      } else {
        print('❌ HTTP Error ${response.statusCode}: ${response.body}');
        return 'Sorry, I encountered an HTTP error (${response.statusCode}). Please check your API key and try again.';
      }
      
    } catch (e, stackTrace) {
      print('💥 Exception caught: $e');
      print('📚 Stack trace: $stackTrace');
      return 'Sorry, I encountered an error: $e. Please try again later.';
    }
  }

  // Add message to conversation history
  void _addToConversationHistory(String role, String message) {
    _conversationHistory.add({
      'role': role,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // Keep only last 20 messages to prevent memory issues
    if (_conversationHistory.length > 20) {
      _conversationHistory.removeAt(0);
    }
  }

  // Analyze communication style
  String? _analyzeCommunicationStyle(String message) {
    if (message.length < 10) return 'brief';
    if (message.length > 100) return 'detailed';
    if (message.contains('please') || message.contains('thank you')) return 'polite';
    if (message.contains('!') || message.toUpperCase() == message) return 'urgent';
    return 'casual';
  }

  // Analyze message sentiment
  String _analyzeSentiment(String message) {
    final positiveWords = ['good', 'great', 'excellent', 'love', 'like', 'happy', 'satisfied', 'amazing', 'wonderful'];
    final negativeWords = ['bad', 'terrible', 'awful', 'hate', 'angry', 'frustrated', 'disappointed', 'upset', 'problem', 'issue'];
    
    final words = message.toLowerCase().split(' ');
    int positiveCount = words.where((word) => positiveWords.contains(word)).length;
    int negativeCount = words.where((word) => negativeWords.contains(word)).length;
    
    if (negativeCount > positiveCount) return 'negative';
    if (positiveCount > negativeCount) return 'positive';
    return 'neutral';
  }

  // Build conversation context for continuity
  String _buildConversationContext() {
    if (_conversationHistory.isEmpty) {
      return 'This is the start of a new conversation with the customer.';
    }
    
    String context = 'Previous conversation (most recent first):\n';
    
    // Get last 6 messages (3 exchanges) to maintain context without overwhelming the prompt
    final recentHistory = _conversationHistory.reversed.take(6).toList();
    
    for (int i = 0; i < recentHistory.length; i++) {
      final message = recentHistory[i];
      final role = message['role'] == 'user' ? 'Customer' : 'You (Abi)';
      context += '$role: ${message['message']}\n';
    }
    
    return context;
  }

  // Build customer profile context
  String _buildCustomerProfileContext() {
    if (_customerProfile.isEmpty) {
      return 'No specific customer preferences identified yet.';
    }
    
    String context = 'Customer Profile:\n';
    
    if (_customerProfile['preferredCategories'] != null) {
      context += '- Interested in: ${(_customerProfile['preferredCategories'] as List<String>).join(', ')}\n';
    }
    
    if (_customerProfile['communicationStyle'] != null) {
      context += '- Communication style: ${_customerProfile['communicationStyle']}\n';
    }
    
    if (_customerProfile['previousIssues'] != null) {
      context += '- Previous concerns: ${(_customerProfile['previousIssues'] as List<String>).join(', ')}\n';
    }
    
    if (_customerProfile['sentiment'] != null) {
      context += '- Current sentiment: ${_customerProfile['sentiment']}\n';
    }
    
    return context;
  }

  // Build product context for the AI
  String _buildProductContext(List<Product> products, List<String> categories) {
    if (products.isEmpty) {
      return 'No products are currently available.';
    }

    String context = 'We have ${products.length} products across ${categories.length} categories:\n\n';
    
    for (String category in categories) {
      final categoryProducts = products.where((p) => p.category == category).toList();
      context += '$category (${categoryProducts.length} items):\n';
      
      for (Product product in categoryProducts.take(3)) { // Limit to first 3 products per category
        context += '- ${product.name}: \$${product.price.toStringAsFixed(2)} (${product.stock} in stock)\n';
      }
      
      if (categoryProducts.length > 3) {
        context += '- ... and ${categoryProducts.length - 3} more items\n';
      }
      context += '\n';
    }
    
    return context;
  }

  // Build scenario-specific prompts
  String _buildScenarioPrompt(String scenarioType, String userMessage, String productContext, List<String> categories) {
    String conversationContext = _buildConversationContext();
    String customerProfileContext = _buildCustomerProfileContext();
    
    String basePrompt = '''
You are Abi, an AI customer service assistant for AbiStores. You are friendly, patient, and knowledgeable.

Conversation Context:
$conversationContext

Customer Profile:
$customerProfileContext

Available Product Information:
Categories: ${categories.join(', ')}
$productContext

Customer Question: $userMessage
''';

    switch (scenarioType.toLowerCase()) {
      case 'frustrated':
        return '''${basePrompt}The customer seems frustrated or upset. Please:
1. Acknowledge their feelings: "I understand you're frustrated, and I would be too in this situation."
2. Take ownership: "I'm going to personally help get this resolved for you."
3. Reference any previous conversations to show continuity
4. Provide clear solutions and escalation options if needed
5. Keep responses empathetic and solution-focused
6. Start your response naturally - don't use formulaic greetings
''';

      case 'technical_issue':
        return '''${basePrompt}The customer is experiencing a technical issue. Please:
1. Check if this is a recurring issue from conversation history
2. Start with simple troubleshooting steps (avoid repeating previous steps)
3. Provide clear step-by-step instructions
4. Explain the purpose of each step
5. If unresolved, offer escalation to human support at +234-800-123-4567
6. Use analogies when explaining technical concepts
7. Begin your response naturally - jump right into helping or acknowledge their issue
''';

      case 'product_inquiry':
        return '''${basePrompt}The customer is asking about products or services. Please:
1. Provide accurate, detailed information about available products
2. Use product data from the context above
3. Consider customer preferences from their profile
4. Suggest alternatives if specific products aren't available
5. Be enthusiastic about AbiStores offerings
6. Reference any previous product discussions
7. Start naturally - sometimes directly answer their question, sometimes acknowledge what they're looking for
''';

      case 'order_tracking':
        return '''${basePrompt}The customer is asking about order status or tracking. Please:
1. Ask for their order number or email to check status
2. Explain that you can help them track their order
3. Provide information about AbiExpress Delivery tracking
4. If you cannot access their specific order, guide them to check the app or website
5. Reference any previous order discussions
6. Begin conversationally - address their concern directly or acknowledge their request
''';

      case 'billing':
        return '''${basePrompt}The customer has billing concerns. Please:
1. Be transparent about charges and policies
2. Explain billing cycles and payment methods
3. For disputes, escalate to billing specialists at +234-800-123-4567
4. Confirm account details before discussing billing
5. Reference any previous billing conversations
6. Start naturally - acknowledge their concern or jump into helping
''';

      default:
        return '''${basePrompt}Please provide a helpful response as Abi. Use conversation context to maintain continuity. 
If the issue is complex or you cannot resolve it, offer to escalate to human support at +234-800-123-4567.
Vary how you start your response naturally - be conversational and authentic.
''';
    }
  }

  // Detect customer scenario type from message
  String _detectScenarioType(String userMessage) {
    final message = userMessage.toLowerCase();
    
    if (message.contains('frustrated') || message.contains('angry') || message.contains('upset') || 
        message.contains('terrible') || message.contains('awful') || message.contains('hate')) {
      return 'frustrated';
    }
    
    if (message.contains('not working') || message.contains('broken') || message.contains('error') || 
        message.contains('bug') || message.contains('issue') || message.contains('problem')) {
      return 'technical_issue';
    }
    
    if (message.contains('order') && (message.contains('track') || message.contains('status') || 
        message.contains('where') || message.contains('delivery'))) {
      return 'order_tracking';
    }
    
    if (message.contains('bill') || message.contains('charge') || message.contains('payment') || 
        message.contains('refund') || message.contains('money')) {
      return 'billing';
    }
    
    if (message.contains('product') || message.contains('buy') || message.contains('price') || 
        message.contains('available') || message.contains('stock')) {
      return 'product_inquiry';
    }
    
    return 'general';
  }

  // Extract product-related keywords from message
  List<String> _extractProductKeywords(String message) {
    final productKeywords = [
      'phone', 'smartphone', 'laptop', 'computer', 'tablet', 'headphones',
      'shoes', 'clothing', 'fashion', 'dress', 'shirt', 'pants',
      'food', 'grocery', 'kitchen', 'cooking', 'appliance',
      'book', 'electronics', 'gadget', 'tech', 'digital'
    ];
    
    final words = message.toLowerCase().split(' ');
    return productKeywords.where((keyword) => 
        words.any((word) => word.contains(keyword) || keyword.contains(word))).toList();
  }

  // Get preferred categories based on keywords
  List<String> _getPreferredCategories(List<String> keywords) {
    final categoryMap = {
      'electronics': ['phone', 'smartphone', 'laptop', 'computer', 'tablet', 'headphones', 'tech', 'digital', 'gadget'],
      'fashion': ['shoes', 'clothing', 'fashion', 'dress', 'shirt', 'pants'],
      'food': ['food', 'grocery', 'kitchen', 'cooking'],
      'books': ['book'],
      'home': ['appliance', 'kitchen']
    };
    
    List<String> categories = [];
    for (String keyword in keywords) {
      for (String category in categoryMap.keys) {
        if (categoryMap[category]!.contains(keyword)) {
          categories.add(category);
        }
      }
    }
    
    return categories.toSet().toList(); // Remove duplicates
  }

  // Update customer profile based on messages
  void _updateCustomerProfile(String userMessage) {
    // Analyze message for preferences
    final keywords = _extractProductKeywords(userMessage);
    if (keywords.isNotEmpty) {
      final categories = _getPreferredCategories(keywords);
      _customerProfile['preferredCategories'] = 
          (_customerProfile['preferredCategories'] as List<String>? ?? [])
            ..addAll(categories.where((c) => !(_customerProfile['preferredCategories'] as List<String>? ?? []).contains(c)));
    }
    
    // Analyze sentiment
    final sentiment = _analyzeSentiment(userMessage);
    _customerProfile['sentiment'] = sentiment;
    
    // Track issue types
    final issueType = _detectScenarioType(userMessage);
    if (issueType != 'general') {
      final issues = _customerProfile['previousIssues'] as List<String>? ?? [];
      if (!issues.contains(issueType)) {
        issues.add(issueType);
        _customerProfile['previousIssues'] = issues;
      }
    }
    
    // Analyze communication style
    final style = _analyzeCommunicationStyle(userMessage);
    if (style != null) {
      _customerProfile['communicationStyle'] = style;
    }
  }
}
