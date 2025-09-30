import 'api_client.dart';

class FAQService {
  final ApiClient _api = ApiClient();

  /// Fetch all FAQs with optional search query
  Future<List<dynamic>> getFAQs({String query = ""}) async {
    final response = await _api.request(
      "/faqs/?search=$query",
      method: "GET",
    );

    final data = _api.parseJson(response);

    if (data is List) {
      return data;
    }

    if (data is Map && data.containsKey("results")) {
      return List.from(data["results"]);
    }

    throw Exception("Unexpected FAQ response format: $data");
  }

  /// Fetch a single FAQ by ID
  Future<Map<String, dynamic>> getFAQById(int id) async {
    final response = await _api.request(
      "/faqs/$id/",
      method: "GET",
    );

    final data = _api.parseJson(response);

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception("Unexpected FAQ detail format: $data");
  }
}
