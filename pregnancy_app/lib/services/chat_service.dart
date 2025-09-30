import 'package:http/http.dart' as http;
import 'api_client.dart';

class ChatsService {
  final ApiClient _api = ApiClient();

  /// Get all my ongoing chats
  Future<List<dynamic>> getChats() async {
    http.Response res = await _api.request("/chats/");
    return _api.parseJson(res);
  }

  /// Start a chat with another user
  Future<Map<String, dynamic>> startChat(int userId) async {
    http.Response res = await _api.request(
      "/chats/start/$userId/",
      method: "POST",
    );
    return _api.parseJson(res);
  }

  /// Get messages in a chat
  Future<List<dynamic>> getMessages(int chatId) async {
    http.Response res = await _api.request("/chats/$chatId/messages/");
    return _api.parseJson(res);
  }

  /// Send a message to a chat
  Future<Map<String, dynamic>> sendMessage(int chatId, String text) async {
    http.Response res = await _api.request(
      "/chats/$chatId/send/",
      method: "POST",
      body: {"text": text},
    );
    return _api.parseJson(res);
  }

  /// Mark a message as read
  Future<Map<String, dynamic>> markAsRead(int messageId) async {
    http.Response res = await _api.request(
      "/messages/$messageId/read/",
      method: "POST",
    );
    return _api.parseJson(res);
  }
}
