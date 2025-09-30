import 'package:flutter/material.dart';

import '../../services/api_key_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiKeyController = TextEditingController();
  
  bool _isLoading = false;
  bool _isValidating = false;
  bool _obscureApiKey = true;
  ApiKeyStatus? _currentStatus;
  String? _maskedApiKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // API Key Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.key,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Gemini API Key',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Current API Key Status
                          if (_maskedApiKey != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Current API Key:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _maskedApiKey!,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (_currentStatus != null) ...[
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          _currentStatus!.isValid
                                              ? Icons.check_circle
                                              : _currentStatus!.isInvalid
                                                  ? Icons.error
                                                  : Icons.help_outline,
                                          color: _currentStatus!.isValid
                                              ? Colors.green
                                              : _currentStatus!.isInvalid
                                                  ? Colors.red
                                                  : Colors.orange,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Status: ${_currentStatus!.statusText}',
                                          style: TextStyle(
                                            color: _currentStatus!.isValid
                                                ? Colors.green
                                                : _currentStatus!.isInvalid
                                                    ? Colors.red
                                                    : Colors.orange,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (_currentStatus!.lastValidation != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Last tested: ${_formatDateTime(_currentStatus!.lastValidation!)}',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // API Key Input Form
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _apiKeyController,
                                  obscureText: _obscureApiKey,
                                  decoration: InputDecoration(
                                    labelText: 'New API Key',
                                    hintText: 'Enter your Gemini API key',
                                    prefixIcon: const Icon(Icons.vpn_key),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureApiKey
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscureApiKey = !_obscureApiKey;
                                        });
                                      },
                                    ),
                                    border: const OutlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Please enter an API key';
                                    }
                                    if (!value.trim().startsWith('AIza') || value.trim().length < 35) {
                                      return 'Invalid API key format. Gemini API keys should start with "AIza" and be at least 35 characters long.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                
                                // Action Buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: _isValidating ? null : _validateApiKey,
                                        icon: _isValidating
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : const Icon(Icons.check_circle),
                                        label: Text(_isValidating ? 'Validating...' : 'Validate'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: _isLoading ? null : _saveApiKey,
                                        icon: _isLoading
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : const Icon(Icons.save),
                                        label: Text(_isLoading ? 'Saving...' : 'Save'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _isValidating ? null : _testCurrentApiKey,
                                        icon: _isValidating
                                            ? const SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(strokeWidth: 2),
                                              )
                                            : const Icon(Icons.play_arrow),
                                        label: Text(_isValidating ? 'Testing...' : 'Test Current'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _isLoading ? null : _clearApiKey,
                                        icon: const Icon(Icons.clear),
                                        label: const Text('Clear'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(color: Colors.red),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Help Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.help_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'How to get a Gemini API Key',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '1. Go to Google AI Studio (https://makersuite.google.com/app/apikey)\n'
                            '2. Sign in with your Google account\n'
                            '3. Click "Create API Key"\n'
                            '4. Copy the generated API key\n'
                            '5. Paste it in the field above and click "Save"',
                            style: TextStyle(height: 1.5),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.warning, color: Colors.amber[700]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Keep your API key secure and never share it publicly. '
                                    'The key is stored securely on your device.',
                                    style: TextStyle(color: Colors.amber[700]),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentApiKey();
  }

  Future<void> _clearApiKey() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear API Key'),
        content: const Text(
          'Are you sure you want to clear the current API key? '
          'This will revert to the default key and may affect chatbot functionality.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        await ApiKeyService.clearApiKey();
        _showSuccessSnackBar('API key cleared successfully');
        await _loadCurrentApiKey();
      } catch (e) {
        _showErrorSnackBar('Error clearing API key: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _loadCurrentApiKey() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final maskedKey = await ApiKeyService.getMaskedApiKey();
      final status = await ApiKeyService.getApiKeyStatus();
      
      setState(() {
        _maskedApiKey = maskedKey;
        _currentStatus = status;
      });
    } catch (e) {
      _showErrorSnackBar('Error loading API key: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveApiKey() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await ApiKeyService.saveApiKey(_apiKeyController.text);
      
      if (success) {
        _showSuccessSnackBar('API key saved successfully');
        await _loadCurrentApiKey();
        _apiKeyController.clear();
      } else {
        _showErrorSnackBar('Failed to save API key. Please check the format.');
      }
    } catch (e) {
      _showErrorSnackBar('Error saving API key: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _testCurrentApiKey() async {
    setState(() {
      _isValidating = true;
    });

    try {
      final currentKey = await ApiKeyService.getApiKey();
      final result = await ApiKeyService.validateApiKey(currentKey);
      
      if (result.isValid) {
        _showSuccessSnackBar('Current API key is working correctly');
        await _loadCurrentApiKey(); // Refresh status
      } else {
        _showErrorSnackBar(result.error ?? 'Current API key is not working');
        await _loadCurrentApiKey(); // Refresh status
      }
    } catch (e) {
      _showErrorSnackBar('Error testing API key: $e');
    } finally {
      setState(() {
        _isValidating = false;
      });
    }
  }

  Future<void> _validateApiKey() async {
    if (_apiKeyController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter an API key to validate');
      return;
    }

    setState(() {
      _isValidating = true;
    });

    try {
      final result = await ApiKeyService.validateApiKey(_apiKeyController.text);
      
      if (result.isValid) {
        _showSuccessSnackBar(result.message ?? 'API key is valid');
      } else {
        _showErrorSnackBar(result.error ?? 'API key validation failed');
      }
    } catch (e) {
      _showErrorSnackBar('Error validating API key: $e');
    } finally {
      setState(() {
        _isValidating = false;
      });
    }
  }
}