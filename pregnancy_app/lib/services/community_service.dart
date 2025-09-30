import 'api_client.dart';

class CommunityService {
  final ApiClient _client = ApiClient();

  Future<List<dynamic>> getPosts() async {
    final response = await _client.request("/community/posts/");
    return _client.parseJson(response);
  }

  Future<Map<String, dynamic>> createPost(Map<String, dynamic> data) async {
    final response = await _client.request(
      "/community/posts/",
      method: "POST",
      body: data,
    );
    return _client.parseJson(response);
  }
}
