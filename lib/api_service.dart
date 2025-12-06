import 'dart:convert';

import 'package:book_library/auth_service.dart';
import 'package:book_library/book_model.dart';
import 'package:http/http.dart' as http;

class ApiService{


  static const String baseUrl = 'http://localhost:8080/api/books';
  //static const String baseUrl = 'http://10.0.2.2:8080/api/books';
  final AuthService _authService = AuthService();

  // Future<Map<String,String>> _getHeaders()async{
  //   final headers = {'content-Type':'application/json'};
  //   final token = authService.getToken();
  //   if (token != null && token.toString().isNotEmpty) {
  //     headers['Authorization']='Bearer ${token.toString().trim()}';
  //   }
  //   return headers;
  // }

  Future<Map<String, String>> _getHeaders() async {
    final headers = {'Content-Type': 'application/json'};
    final token = await _authService.getToken();

    if (token != null && token.isNotEmpty) {
      // Remove any whitespace and ensure proper format
      final cleanToken = token.trim();
      headers['Authorization'] = 'Bearer $cleanToken';

      // Debug print (remove in production)
      print('Sending token: Bearer ${cleanToken.substring(0, 20)}...');
    } else {
      print('WARNING: No token found!');
    }

    return headers;
  }


  void _handleError(http.Response response) {
    if (response.statusCode == 401) {
      throw Exception('Unauthorized. Please login again.');
    } else if (response.statusCode == 403) {
      throw Exception('Access forbidden. Please check your permissions.');
    } else {
      throw Exception('Request failed with status: ${response.statusCode}');
    }
  }

  Future<List<Book>> getAllBooks() async{

   try{
     final headers = await _getHeaders();
     print('GET $baseUrl');

     final response = await http.get(Uri.parse(baseUrl),
         headers:headers);
     print('Response status: ${response.statusCode}');
     if(response.statusCode == 200){
       List<dynamic> body = jsonDecode(response.body);
       List<Book> books = body.map((json)=> Book.fromJson(json)).toList();
       return books;
     }else{
       _handleError(response);
       return [];
     }
   }catch(e){
     print('Error in getAllBooks: $e');
     rethrow;
   }

  }

  Future<Book> getBookById(int id) async {

    final response = await http.get(Uri.parse('$baseUrl/$id'),headers:await _getHeaders());
    if(response.statusCode == 200 ){

      return Book.fromJson(jsonDecode(response.body));

    }else{
      throw Exception('Failed to Load Book');
    }

  }

  Future<Book> createBook(Book book)  async{

    final response = await http.post(Uri.parse(baseUrl),
    headers: await _getHeaders(),
    body: jsonEncode(book.toJson()));

    if(response.statusCode == 201){
      return Book.fromJson(jsonDecode(response.body));
    }else{
      throw Exception('Failed to save Book');
    }
  }

  Future<Book> updateBook(Book book,int id) async {
    final response = await http.put(Uri.parse('$baseUrl/$id'),
        headers:await _getHeaders(),
        body: jsonEncode(book.toJson()));
    if(response.statusCode == 200){
      return Book.fromJson(jsonDecode(response.body));
    }else{
      throw Exception('Failed to Update book');
    }

  }



  Future<Book> deleteBook(int id) async{

    final response = await http.delete(Uri.parse('$baseUrl/$id'),headers:await _getHeaders());
    if(response.statusCode == 200){
      return jsonDecode(response.body);

    }else{
      throw Exception('Failed to Delete Book');
    }
  }



}