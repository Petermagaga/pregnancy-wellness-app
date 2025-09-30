import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl = "http://127.0.0.1:8000/api"; // change in production
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  // ========================= REGISTER =========================
  Future<Map<String, dynamic>> register(String username, String email, String password, String confirmPassword) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/register/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "email": email,
          "password": password,
          "confirmPassword": confirmPassword, 
        }),
      );

      if (response.statusCode == 201) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else {
        return {"success": false, "error": jsonDecode(response.body)};
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ========================= LOGIN =========================
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/token/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": username,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storage.write(key: "access", value: data["access"]);
        await storage.write(key: "refresh", value: data["refresh"]);
        return {"success": true, "data": data};
      } else {
        return {"success": false, "error": jsonDecode(response.body)};
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ========================= REFRESH TOKEN =========================
  Future<bool> refreshAccessToken() async {
    final refresh = await storage.read(key: "refresh");
    if (refresh == null) return false;

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/token/refresh/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refresh": refresh}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await storage.write(key: "access", value: data["access"]);
        return true;
      } else {
        await logout(); // refresh also failed → force logout
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // ========================= GET LOGGED USER =========================
  Future<Map<String, dynamic>> getUser() async {
    String? token = await storage.read(key: "access");

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/user/"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        // Access token expired → try refresh
        final refreshed = await refreshAccessToken();
        if (refreshed) {
          token = await storage.read(key: "access");
          final retryResponse = await http.get(
            Uri.parse("$baseUrl/user/"),
            headers: {"Authorization": "Bearer $token"},
          );
          if (retryResponse.statusCode == 200) {
            return {"success": true, "data": jsonDecode(retryResponse.body)};
          }
        }
        return {"success": false, "error": "Session expired. Please log in again."};
      } else {
        return {"success": false, "error": jsonDecode(response.body)};
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  // ========================= GET PROFILE (extra) =========================
  Future<Map<String, dynamic>> getProfile() async {
    String? token = await storage.read(key: "access");

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/profile/"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (response.statusCode == 200) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else if (response.statusCode == 401) {
        final refreshed = await refreshAccessToken();
        if (refreshed) {
          token = await storage.read(key: "access");
          final retryResponse = await http.get(
            Uri.parse("$baseUrl/profile/"),
            headers: {"Authorization": "Bearer $token"},
          );
          if (retryResponse.statusCode == 200) {
            return {"success": true, "data": jsonDecode(retryResponse.body)};
          }
        }
        return {"success": false, "error": "Session expired. Please log in again."};
      } else {
        return {"success": false, "error": jsonDecode(response.body)};
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }

  

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final token = await storage.read(key: "access");
    if (token == null) return {"success": false, "error": "Not logged in"};

    try {
      final response = await http.patch(
        Uri.parse("$baseUrl/profile/"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else {
        return {"success": false, "error": jsonDecode(response.body)};
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
}


// ========================= CHANGE PASSWORD =========================
Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword, String confirmPassword) async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.put(
      Uri.parse("$baseUrl/profile/change-password/"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "old_password": oldPassword,
        "new_password": newPassword,
        "confirm_password": confirmPassword,
      }),
    );

    if (response.statusCode == 200) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

// ========================= PROFILE COMPLETION =========================
Future<Map<String, dynamic>> getProfileCompletion() async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.get(
      Uri.parse("$baseUrl/profile/completion/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

// ========================= UPLOAD PROFILE PICTURE =========================
Future<Map<String, dynamic>> uploadProfilePicture(
  String? filePath, {
  List<int>? bytes,
  String? filename,
}) async {
  final token = await storage.read(key: "access");
  if (token == null) {
    return {"success": false, "error": "Not logged in"};
  }

  try {
    final uri = Uri.parse("$baseUrl/profile/upload-picture/"); // ✅ fixed URL
    final request = http.MultipartRequest("PATCH", uri);
    request.headers["Authorization"] = "Bearer $token";

    if (bytes != null && filename != null) {
      // ✅ Web upload (bytes)
      request.files.add(
        http.MultipartFile.fromBytes("profile_picture", bytes, filename: filename),
      );
    } else if (filePath != null) {
      // ✅ Mobile upload (path)
      request.files.add(
        await http.MultipartFile.fromPath("profile_picture", filePath),
      );
    } else {
      return {"success": false, "error": "No image provided"};
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

  // =========== Fetch Pregnancy ===========
  Future<Map<String, dynamic>> getPregnancy() async {
    final token = await storage.read(key: "access");
    final response = await http.get(
      Uri.parse("$baseUrl/pregnancy/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load pregnancy data");
    }
  }

  // =========== Fetch Journal ===========
  Future<List<dynamic>> getJournal() async {
    final token = await storage.read(key: "access");
    final response = await http.get(
      Uri.parse("$baseUrl/journal/"),
      headers: {"Authorization": "Bearer $token"},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load journal entries");
    }
  }


// ========================= GET NUTRITION ADVICE =========================
Future<Map<String, dynamic>> getNutritionAdvice() async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.get(
      Uri.parse("$baseUrl/nutrition/"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}



// ========================= GET NOTIFICATIONS =========================
Future<Map<String, dynamic>> getNotifications() async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.get(
      Uri.parse("$baseUrl/notifications/"), // ✅ FIXED endpoint
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {"success": true, "data": data};
    } else {
      return {"success": false, "error": "Failed to fetch notifications"};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

// ========================= MARK AS READ =========================
Future<Map<String, dynamic>> markAsRead(int id) async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.patch(
      Uri.parse("$baseUrl/notifications/$id/read/"), // ✅ PATCH to mark read
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return {"success": true, "data": jsonDecode(response.body)};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

// ========================= CLEAR ALL NOTIFICATIONS =========================
Future<Map<String, dynamic>> clearAllNotifications() async {
  final token = await storage.read(key: "access");
  if (token == null) return {"success": false, "error": "Not logged in"};

  try {
    final response = await http.delete(
      Uri.parse("$baseUrl/notifications/clear/"), // ✅ matches Django route
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 204) {
      return {"success": true, "data": "All notifications cleared"};
    } else {
      return {"success": false, "error": jsonDecode(response.body)};
    }
  } catch (e) {
    return {"success": false, "error": e.toString()};
  }
}

  // ========================= LOGOUT =========================
  Future<void> logout() async {
    await storage.deleteAll();
  }
}
