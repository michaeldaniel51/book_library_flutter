import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AuthService {

  static const String baseUrl = 'http://localhost:8080/api/auth';
 // static const String baseUrl = 'http://10.0.2.2:8080/api/auth';
  String? _token;


  Future<String?> getToken()async{
    if(_token !=null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token')?.trim();
    return _token;
  }

  Future<void> saveToken(String token)async{
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token',token.trim());
  }

  Future<void> clearToken()async{
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  Future<bool> isLoggedIn()async{
    final token = await getToken();
    return token !=null && token.isNotEmpty;
  }


  Future<Map<String,dynamic>> register({required String username,
    required String email,
    required String password,
    required String fullName,})async{

    final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers:  {'Content-Type': 'application/json'},
        body:jsonEncode({'username' : username,
                          'email' : email,
                          'password' : password,
                          'fullName' : fullName}));

    if (response.statusCode == 201){
      return jsonDecode(response.body);
    }else{
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Registration Failed');
    }

}


  Future<Map<String,dynamic>> login({
    required String username,
    required String password})async{

   final response = await http.post(Uri.parse('$baseUrl/login'),
   headers:{'Content-Type': 'application/json'},
   body: jsonEncode({
     'username': username,
     'password' : password
   }));

   if(response.statusCode == 200){
     final data = jsonDecode(response.body);
     await saveToken(data['token']);
     return data;
   }else{
     final error = jsonDecode(response.body);
     throw Exception(error['message'] ?? 'login Failed');
   }

}

  Future<void> logout()async{
    await clearToken();
  }


}