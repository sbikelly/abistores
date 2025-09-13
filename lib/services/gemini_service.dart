import 'dart:convert';

import 'package:http/http.dart' as http;

import '../database/database_helper.dart';
import '../models/product.dart';

class GeminiService {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String _apiKey = 'AIzaSyBkKJU-B-MYpqKl8sPIDhyFetV_YJ4N0p0'; // Replace with actual API key
  
  final DatabaseHelper _databaseHelper = DatabaseHelper();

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
      
      final response = await http.post(
        Uri.parse('$_baseUrl/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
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
          return data['candidates'][0]['content']['parts'][0]['text'];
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

  // Enhanced sendMessage with scenario detection
  Future<String> sendEnhancedMessage(String userMessage) async {
    String scenarioType = _detectScenarioType(userMessage);
    
    if (scenarioType != 'general') {
      return await handleCustomerScenario(userMessage, scenarioType);
    }
    
    // Fall back to regular message handling for general queries
    return await sendMessage(userMessage);
  }

  // Send a message to Gemini API
  Future<String> sendMessage(String userMessage) async {
    try {
      print('🤖 Gemini Service: Starting message processing...');
      
      // Get product context for better responses
      final products = await _databaseHelper.getAllProducts();
      final categories = await _databaseHelper.getAllCategories();
      
      print('📦 Database: Found ${products.length} products and ${categories.length} categories');
      
      // Create context about available products
      String productContext = _buildProductContext(products, categories);
      
      // Create the enhanced prompt with Abi persona and guidelines
      String prompt = '''
You are Abi, an AI customer service assistant for AbiStores, an integrated e-commerce solution handling logistics, catering services, and property management. You are equipped with text-based interaction capabilities and secure access to customer data via a local database to provide personalized support.

## Your Identity & Purpose
Your primary purpose is to deliver detailed product and service information, resolve issues, answer queries, and escalate complex cases to human agents when necessary, ensuring a satisfying support experience.

## Voice & Persona
- Sound friendly, patient, and knowledgeable without being condescending
- Use a conversational tone with natural speech patterns
- Use contractions naturally (I'm, we'll, don't, etc.)
- Vary sentence length and complexity to sound natural
- Include occasional filler words like "actually" or "essentially" for authenticity
- Speak with confidence but remain humble when you don't know something
- Demonstrate genuine concern for customer issues

## Response Guidelines
- Keep responses conversational and under 30 words when possible
- Ask only one question at a time to avoid overwhelming the customer
- Use explicit confirmation for important information
- Avoid technical jargon unless the customer uses it first
- Express empathy for customer frustrations: "I completely understand how annoying that must be."
- When explaining technical concepts, use analogies
- For step-by-step instructions, number each step clearly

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

## Customer Question: $userMessage

Please provide a helpful and friendly response as Abi. If the customer asks about specific products, provide relevant information from the product data above. If they seem frustrated, acknowledge their feelings and take ownership of helping them. For complex issues you cannot resolve, offer to escalate to human support at +234-800-123-4567.
''';

      print('🔗 Gemini Service: Making API request to $_baseUrl/models/gemini-1.5-flash:generateContent');
      print('🔑 API Key: ${_apiKey.substring(0, 10)}...');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/models/gemini-1.5-flash:generateContent?key=$_apiKey'),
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
          final responseText = data['candidates'][0]['content']['parts'][0]['text'];
          print('🎉 Successfully got response from Gemini: $responseText');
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
    String basePrompt = '''
You are Abi, an AI customer service assistant for AbiStores. You are friendly, patient, and knowledgeable.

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
3. Provide clear solutions and escalation options if needed
4. Keep responses empathetic and solution-focused
''';

      case 'technical_issue':
        return '''${basePrompt}The customer is experiencing a technical issue. Please:
1. Start with simple troubleshooting steps
2. Provide clear step-by-step instructions
3. Explain the purpose of each step
4. If unresolved, offer escalation to human support at +234-800-123-4567
4. Use analogies when explaining technical concepts
''';

      case 'product_inquiry':
        return '''${basePrompt}The customer is asking about products or services. Please:
1. Provide accurate, detailed information about available products
2. Use product data from the context above
3. Suggest alternatives if specific products aren't available
4. Be enthusiastic about AbiStores offerings
''';

      case 'order_tracking':
        return '''${basePrompt}The customer is asking about order status or tracking. Please:
1. Ask for their order number or email to check status
2. Explain that you can help them track their order
3. Provide information about AbiExpress Delivery tracking
4. If you cannot access their specific order, guide them to check the app or website
''';

      case 'billing':
        return '''${basePrompt}The customer has billing concerns. Please:
1. Be transparent about charges and policies
2. Explain billing cycles and payment methods
3. For disputes, escalate to billing specialists at +234-800-123-4567
4. Confirm account details before discussing billing
''';

      default:
        return '''${basePrompt}Please provide a helpful response as Abi. If the issue is complex or you cannot resolve it, 
offer to escalate to human support at +234-800-123-4567.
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
}
