import 'dart:convert';
import 'package:http/http.dart' as http;
import 'user_model.dart';
import 'auth_service.dart';

class UserService {
 // static const String baseUrl = 'http://10.0.2.2:8080/api/users';
  static const String baseUrl = 'http://localhost:8080/api/users';
  final AuthService _authService = AuthService();

  // Get headers with auth token
  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    final token = await _authService.getToken();

    if (token != null && token.isNotEmpty) {
      final cleanToken = token.trim();
      headers['Authorization'] = 'Bearer $cleanToken';
    }

    return headers;
  }

  // Handle HTTP errors
  void _handleError(http.Response response) {
    if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception('Access forbidden.');
    } else {
      throw Exception('Request failed with status: ${response.statusCode}');
    }
  }

  // GET all users
  Future<List<UserModel>> getAllUsers() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: headers,
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        List<UserModel> users = body.map((json) => UserModel.fromJson(json)).toList();
        return users;
      } else {
        _handleError(response);
        return [];
      }
    } catch (e) {
      print('Error in getAllUsers: $e');
      rethrow;
    }
  }

  // GET user by ID
  Future<UserModel?> getUserById(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        _handleError(response);
        return null;
      }
    } catch (e) {
      print('Error in getUserById: $e');
      rethrow;
    }
  }

  // GET user by username
  Future<UserModel?> getUserByUsername(String username) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/username/$username'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        _handleError(response);
        return null;
      }
    } catch (e) {
      print('Error in getUserByUsername: $e');
      rethrow;
    }
  }

  // GET user statistics
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/stats'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        _handleError(response);
        return {};
      }
    } catch (e) {
      print('Error in getUserStats: $e');
      rethrow;
    }
  }
}