import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final storage = const FlutterSecureStorage();

  final String baseUrl = "http://127.0.0.1:8000/api"; // replace with your backend

  Future<bool> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/account/login/");
    final response = await http.post(
      url,
      body: {
        "email": email,
        "password": password,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: "access", value: data["access"]);
      await storage.write(key: "refresh", value: data["refresh"]);
      return true;
    }
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    final url = Uri.parse("$baseUrl/account/register/");
    final response = await http.post(
      url,
      body: {
        "username": username,
        "email": email,
        "password": password,
      },
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      await storage.write(key: "access", value: data["access"]);
      await storage.write(key: "refresh", value: data["refresh"]);
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await storage.deleteAll();
  }
}
