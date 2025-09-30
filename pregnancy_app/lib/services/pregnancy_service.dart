// lib/services/pregnancy_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PregnancyService {
  static const String baseUrl = "http://127.0.0.1:8000/api"; // change for device/emulator
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  // Fetch pregnancy data
  Future<Map<String, dynamic>?> getPregnancy() async {
    final token = await storage.read(key: "access");
    if (token == null) return null;

    try {
      final resp = await http.get(
        Uri.parse("$baseUrl/pregnancy/"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (resp.statusCode == 200) {
        return json.decode(resp.body) as Map<String, dynamic>;
      } else {
        // debug print
        print("getPregnancy failed (${resp.statusCode}): ${resp.body}");
        return null;
      }
    } catch (e) {
      print("getPregnancy error: $e");
      return null;
    }
  }

  // Update pregnancy start_date — now a named parameter for clarity
  Future<Map<String, dynamic>?> updatePregnancy({required String startDate}) async {
    final token = await storage.read(key: "access");
    if (token == null) return null;

    try {
      final resp = await http.patch(
        Uri.parse("$baseUrl/pregnancy/"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: json.encode({"start_date": startDate}),
      );

      if (resp.statusCode == 200) {
        return json.decode(resp.body) as Map<String, dynamic>;
      } else {
        print("updatePregnancy failed (${resp.statusCode}): ${resp.body}");
        return null;
      }
    } catch (e) {
      print("updatePregnancy error: $e");
      return null;
    }
  }
}
