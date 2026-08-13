import 'dart:convert';
import 'package:http/http.dart' as http;
import 'student.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080';
  String? _token;

  Future<void> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode != 200) {
      throw Exception('Login failed');
    }
    _token = jsonDecode(response.body)['token'] as String;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<List<Student>> listStudents() async {
    final response = await http.get(Uri.parse('$baseUrl/api/students'), headers: _headers);
    _ensureSuccess(response);
    final data = jsonDecode(response.body) as List<dynamic>;
    return data.map((item) => Student.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Student> createStudent(Student student) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/students'),
      headers: _headers,
      body: jsonEncode(student.toJson()),
    );
    _ensureSuccess(response);
    return Student.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Student> updateStudent(int id, Student student) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/students/$id'),
      headers: _headers,
      body: jsonEncode(student.toJson()),
    );
    _ensureSuccess(response);
    return Student.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteStudent(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/students/$id'), headers: _headers);
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var message = 'Request failed (${response.statusCode})';
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        message = (body['error'] ?? message).toString();
      } catch (_) {
        // Keep the HTTP status message when the body is not JSON.
      }
      throw Exception(message);
    }
  }
}
