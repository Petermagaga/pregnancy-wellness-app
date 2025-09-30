import 'api_client.dart';

class HealthService {
  final ApiClient _client = ApiClient();

  Future<List<dynamic>> getAppointments() async {
    final response = await _client.request("/appointments/");
    return _client.parseJson(response);
  }

  Future<Map<String, dynamic>> createAppointment(Map<String, dynamic> data) async {
    final response = await _client.request(
      "/appointments/",
      method: "POST",
      body: data,
    );
    return _client.parseJson(response);
  }

  Future<void> deleteAppointment(int id) async {
    final response = await _client.request(
      "/appointments/$id/",
      method: "DELETE",
    );
    if (response.statusCode != 204) {
      throw Exception("Failed to delete appointment");
    }
  }
}
