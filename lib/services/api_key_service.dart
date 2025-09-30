import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiKeyService {
  static const String _apiKeyStorageKey = 'gemini_api_key';
  static const String _apiKeyStatusKey = 'api_key_status';
  static const String _lastValidationKey = 'last_validation_time';
  
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Default API key for fallback
  static const String _defaultApiKey = 'AIzaSyDJCTY6GUXKAsyoEwV2RBzmWaspPGxGR_M';

  /// Clear stored API key
  static Future<void> clearApiKey() async {
    try {
      await _secureStorage.delete(key: _apiKeyStorageKey);
      await _secureStorage.delete(key: _apiKeyStatusKey);
      await _secureStorage.delete(key: _lastValidationKey);
    } catch (e) {
      print('Error clearing API key: $e');
    }
  }

  /// Get the current API key from secure storage
  static Future<String> getApiKey() async {
    try {
      final storedKey = await _secureStorage.read(key: _apiKeyStorageKey);
      return storedKey ?? _defaultApiKey;
    } catch (e) {
      print('Error reading API key: $e');
      return _defaultApiKey;
    }
  }

  /// Get the last validation status
  static Future<ApiKeyStatus> getApiKeyStatus() async {
    try {
      final status = await _secureStorage.read(key: _apiKeyStatusKey);
      final lastValidation = await _secureStorage.read(key: _lastValidationKey);
      
      DateTime? lastValidationTime;
      if (lastValidation != null) {
        lastValidationTime = DateTime.tryParse(lastValidation);
      }

      return ApiKeyStatus(
        status: status ?? 'unknown',
        lastValidation: lastValidationTime,
      );
    } catch (e) {
      print('Error getting API key status: $e');
      return ApiKeyStatus(
        status: 'unknown',
        lastValidation: null,
      );
    }
  }

  /// Get API key info for display (masked)
  static Future<String> getMaskedApiKey() async {
    try {
      final apiKey = await getApiKey();
      if (apiKey == _defaultApiKey) {
        return 'Using default API key (not configured)';
      }
      
      // Mask the API key for display
      if (apiKey.length > 8) {
        return '${apiKey.substring(0, 8)}...${apiKey.substring(apiKey.length - 4)}';
      }
      return '***';
    } catch (e) {
      return 'Error loading API key';
    }
  }

  /// Check if API key is configured (not using default)
  static Future<bool> isApiKeyConfigured() async {
    try {
      final storedKey = await _secureStorage.read(key: _apiKeyStorageKey);
      return storedKey != null && storedKey.isNotEmpty;
    } catch (e) {
      print('Error checking API key configuration: $e');
      return false;
    }
  }

  /// Save API key to secure storage
  static Future<bool> saveApiKey(String apiKey) async {
    try {
      if (apiKey.trim().isEmpty) {
        return false;
      }

      // Validate the API key format
      if (!_isValidApiKeyFormat(apiKey)) {
        return false;
      }

      await _secureStorage.write(key: _apiKeyStorageKey, value: apiKey.trim());
      await _secureStorage.write(key: _apiKeyStatusKey, value: 'unknown');
      await _secureStorage.write(
        key: _lastValidationKey, 
        value: DateTime.now().toIso8601String(),
      );
      
      return true;
    } catch (e) {
      print('Error saving API key: $e');
      return false;
    }
  }

  /// Test API key by making a simple request to Gemini API
  static Future<ApiKeyValidationResult> validateApiKey(String apiKey) async {
    try {
      if (apiKey.trim().isEmpty) {
        return ApiKeyValidationResult(
          isValid: false,
          error: 'API key cannot be empty',
        );
      }

      if (!_isValidApiKeyFormat(apiKey)) {
        return ApiKeyValidationResult(
          isValid: false,
          error: 'Invalid API key format. Gemini API keys should start with "AIza"',
        );
      }

      // Make a simple test request to Gemini API
      final response = await http.post(
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': 'Hello, this is a test message.'}]}],
          'generationConfig': {
            'temperature': 0.1,
            'maxOutputTokens': 10,
          }
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Check if we got a valid response (even if no text content)
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          // API key is valid
          await _secureStorage.write(key: _apiKeyStatusKey, value: 'valid');
          await _secureStorage.write(
            key: _lastValidationKey, 
            value: DateTime.now().toIso8601String(),
          );
          
          return ApiKeyValidationResult(
            isValid: true,
            message: 'API key is valid and working',
          );
        } else {
          return ApiKeyValidationResult(
            isValid: false,
            error: 'Invalid response format from API',
          );
        }
      } else if (response.statusCode == 400) {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Invalid API key';
        
        await _secureStorage.write(key: _apiKeyStatusKey, value: 'invalid');
        
        return ApiKeyValidationResult(
          isValid: false,
          error: errorMessage,
        );
      } else {
        await _secureStorage.write(key: _apiKeyStatusKey, value: 'error');
        
        return ApiKeyValidationResult(
          isValid: false,
          error: 'API request failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      await _secureStorage.write(key: _apiKeyStatusKey, value: 'error');
      
      return ApiKeyValidationResult(
        isValid: false,
        error: 'Network error: ${e.toString()}',
      );
    }
  }

  /// Validate API key format (basic validation)
  static bool _isValidApiKeyFormat(String apiKey) {
    // Gemini API keys typically start with 'AIza' and are 39 characters long
    return apiKey.trim().startsWith('AIza') && apiKey.trim().length >= 35;
  }
}

/// API key status information
class ApiKeyStatus {
  final String status; // 'valid', 'invalid', 'error', 'unknown'
  final DateTime? lastValidation;

  ApiKeyStatus({
    required this.status,
    this.lastValidation,
  });

  bool get hasError => status == 'error';
  bool get isInvalid => status == 'invalid';
  bool get isUnknown => status == 'unknown';
  bool get isValid => status == 'valid';

  String get statusDescription {
    switch (status) {
      case 'valid':
        return 'API key is working correctly';
      case 'invalid':
        return 'API key is not valid or has expired';
      case 'error':
        return 'Error occurred while testing API key';
      case 'unknown':
      default:
        return 'API key has not been tested yet';
    }
  }

  String get statusText {
    switch (status) {
      case 'valid':
        return 'Valid';
      case 'invalid':
        return 'Invalid';
      case 'error':
        return 'Error';
      case 'unknown':
      default:
        return 'Unknown';
    }
  }
}

/// Result of API key validation
class ApiKeyValidationResult {
  final bool isValid;
  final String? message;
  final String? error;

  ApiKeyValidationResult({
    required this.isValid,
    this.message,
    this.error,
  });

  @override
  String toString() {
    if (isValid) {
      return message ?? 'Valid';
    } else {
      return error ?? 'Invalid';
    }
  }
}
