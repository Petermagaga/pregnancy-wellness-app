import 'package:http/http.dart' as http;
import 'api_client.dart';

class FriendsService {
  final ApiClient _api = ApiClient();

  // Get my friends list
  Future<List<dynamic>> getFriends() async {
    http.Response res = await _api.request("/friends/");
    return _api.parseJson(res);
  }

  // Friend suggestions
  Future<List<dynamic>> getSuggestions() async {
    http.Response res = await _api.request("/friends/suggestions/");
    return _api.parseJson(res);
  }

  // Pending friend requests
  Future<List<dynamic>> getPendingRequests() async {
    http.Response res = await _api.request("/friend-requests/pending/");
    return _api.parseJson(res);
  }

  // Send a friend request
  Future<dynamic> sendFriendRequest(int userId) async {
    http.Response res = await _api.request(
      "/friend-requests/send/",
      method: "POST",
      body: {"to_user": userId},
    );
    return _api.parseJson(res);
  }

  // Accept or reject a request
  Future<dynamic> respondFriendRequest(int requestId, String action) async {
    http.Response res = await _api.request(
      "/friend-requests/respond/$requestId/",
      method: "POST",
      body: {"action": action}, // "accept" or "reject"
    );
    return _api.parseJson(res);
  }
}
