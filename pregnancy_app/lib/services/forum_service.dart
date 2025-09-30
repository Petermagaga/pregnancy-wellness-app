import 'package:http/http.dart' as http;
import 'api_client.dart';

class ForumService {
  final ApiClient _api = ApiClient();

  // ✅ List forum messages (handles pagination or plain list)
  Future<List<dynamic>> getMessages({String? hashtag}) async {
    String endpoint = "/forum/messages/";
    if (hashtag != null) {
      endpoint += "?hashtag=$hashtag";
    }

    http.Response res = await _api.request(endpoint);
    final data = _api.parseJson(res);

    // If pagination is enabled in Django
    if (data is Map<String, dynamic> && data.containsKey("results")) {
      return data["results"] as List<dynamic>;
    }

    // If pagination is disabled (plain list response)
    if (data is List) {
      return data;
    }

    return [];
  }

  // ✅ Post a new forum message (returns the created message object)
  Future<Map<String, dynamic>> postMessage(String text) async {
    http.Response res = await _api.request(
      "/forum/messages/",
      method: "POST",
      body: {"text": text},
    );

    final data = _api.parseJson(res);

    // API should return the created message as an object
    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception("Unexpected response when posting message: $data");
  }
}
