import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class JournalService {
  static const String baseUrl = "http://127.0.0.1:8000/api";
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  // Fetch journal entries
  Future<List<Map<String, dynamic>>> getJournalEntries() async {
    final token = await storage.read(key: "access");
    final response = await http.get(
      Uri.parse("$baseUrl/journal/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    } else {
      print("Failed to fetch journal entries: ${response.body}");
      return [];
    }
  }

  // Create a new entry
  Future<Map<String, dynamic>?> createEntry({
    required String mood,
    required String symptoms,
    required String notes,
  }) async {
    final token = await storage.read(key: "access");
    final response = await http.post(
      Uri.parse("$baseUrl/journal/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: json.encode({
        "mood": mood,
        "symptoms": symptoms,
        "notes": notes,
      }),
    );

    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      print("Failed to create entry: ${response.body}");
      return null;
    }
  }
}
