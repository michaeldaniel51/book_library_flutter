import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TokenTestScreen extends StatefulWidget {
  const TokenTestScreen({Key? key}) : super(key: key);

  @override
  State<TokenTestScreen> createState() => _TokenTestScreenState();
}

class _TokenTestScreenState extends State<TokenTestScreen> {
  final _authService = AuthService();
  String? _token;
  String _testResult = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = await _authService.getToken();
    setState(() {
      _token = token;
    });
  }

  Future<void> _testToken() async {
    if (_token == null) {
      setState(() {
        _testResult = 'No token found. Please login first.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _testResult = 'Testing...';
    });

    try {
      // Test with backend debug endpoint
      final response = await http.get(
       // Uri.parse('http://localhost:8080/api/test/auth'),
        Uri.parse('http://10.0.2.2:8080/api/test/auth'),
        headers: {
          'Authorization': 'Bearer ${_token!.trim()}',
        },
      );

      final result = jsonDecode(response.body);

      setState(() {
        _testResult = '''
Status: ${result['status']}
Authenticated: ${result['authenticated']}
Token Length: ${result['tokenLength'] ?? 'N/A'}
Has Whitespace: ${result['hasWhitespace'] ?? 'N/A'}
Has Newline: ${result['hasNewline'] ?? 'N/A'}
Token Start: ${result['tokenStart'] ?? 'N/A'}

Response Code: ${response.statusCode}
''';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testBooksEndpoint() async {
    if (_token == null) {
      setState(() {
        _testResult = 'No token found. Please login first.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _testResult = 'Testing books endpoint...';
    });

    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8080/api/books'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_token!.trim()}',
        },
      );

      setState(() {
        _testResult = '''
Books Endpoint Test:
Status Code: ${response.statusCode}
Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...
''';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _testResult = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Token Tester'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Current Token:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: _token != null
                              ? () {
                            Clipboard.setData(ClipboardData(text: _token!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Token copied!')),
                            );
                          }
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_token != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: SelectableText(
                          _token!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Length: ${_token!.length}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        'Has whitespace: ${_token!.contains(' ') || _token!.contains('\n')}',
                        style: TextStyle(
                          color: (_token!.contains(' ') || _token!.contains('\n'))
                              ? Colors.red
                              : Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else
                      const Text('No token found'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _testToken,
              child: const Text('Test Token (Debug Endpoint)'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _isLoading ? null : _testBooksEndpoint,
              child: const Text('Test Books Endpoint'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadToken,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
              child: const Text('Reload Token'),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Results:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: SelectableText(
                        _testResult.isEmpty ? 'No test run yet' : _testResult,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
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
}