import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static const String baseUrl = "http://127.0.0.1:8000/api";
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // =============================
  // Token Helpers
  // =============================
  Future<String?> _getAccessToken() async =>
      await _storage.read(key: "access");

  Future<String?> _getRefreshToken() async =>
      await _storage.read(key: "refresh");

  Future<void> _saveAccessToken(String token) async =>
      await _storage.write(key: "access", value: token);

  // =============================
  // Token Refresh
  // =============================
  Future<bool> _refreshToken() async {
    final refresh = await _getRefreshToken();
    if (refresh == null) return false;

    final response = await http.post(
      Uri.parse("$baseUrl/token/refresh/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"refresh": refresh}),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      await _saveAccessToken(data["access"]);
      return true;
    }
    return false;
  }

  // =============================
  // Centralized Request Handler
  // =============================
  Future<http.Response> request(
    String endpoint, {
    String method = "GET",
    Map<String, String>? headers,
    dynamic body,
  }) async {
    String? token = await _getAccessToken();

    var finalHeaders = {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
      ...?headers,
    };

    Uri url = Uri.parse("$baseUrl$endpoint");
    http.Response response;

    try {
      switch (method.toUpperCase()) {
        case "POST":
          response = await http.post(url,
              headers: finalHeaders, body: json.encode(body));
          break;
        case "PUT":
          response = await http.put(url,
              headers: finalHeaders, body: json.encode(body));
          break;
        case "DELETE":
          response = await http.delete(url, headers: finalHeaders);
          break;
        default:
          response = await http.get(url, headers: finalHeaders);
      }

      // Retry with refreshed token if expired
      if (response.statusCode == 401) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          token = await _getAccessToken();
          finalHeaders["Authorization"] = "Bearer $token";

          switch (method.toUpperCase()) {
            case "POST":
              response = await http.post(url,
                  headers: finalHeaders, body: json.encode(body));
              break;
            case "PUT":
              response = await http.put(url,
                  headers: finalHeaders, body: json.encode(body));
              break;
            case "DELETE":
              response = await http.delete(url, headers: finalHeaders);
              break;
            default:
              response = await http.get(url, headers: finalHeaders);
          }
        }
      }

      return response;
    } catch (e) {
      throw Exception("Network error: $e");
    }
  }

  // =============================
  // Safe JSON Decode
  // =============================
  dynamic parseJson(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception(
          "API Error: ${response.statusCode} -> ${response.body}");
    }
  }
}
