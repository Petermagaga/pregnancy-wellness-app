import 'api_client.dart';
import 'package:http/http.dart' as http;

class AppointmentService {
  final ApiClient _api = ApiClient();

  /// Get all appointments
  Future<List<dynamic>> getAppointments() async {
    http.Response res = await _api.request("/appointments/");
    final data = _api.parseJson(res);
    return data is List ? data : (data["results"] ?? []);
  }

  /// Get single appointment
  Future<Map<String, dynamic>> getAppointment(int id) async {
    http.Response res = await _api.request("/appointments/$id/");
    return _api.parseJson(res);
  }

  /// Create appointment
  Future<Map<String, dynamic>> createAppointment(Map<String, dynamic> data) async {
    http.Response res = await _api.request(
      "/appointments/",
      method: "POST",
      body: data,
    );
    return _api.parseJson(res);
  }

  /// Update appointment (use PATCH for partial updates)
  Future<Map<String, dynamic>> updateAppointment(int id, Map<String, dynamic> data,
      {bool fullUpdate = false}) async {
    http.Response res = await _api.request(
      "/appointments/$id/",
      method: fullUpdate ? "PUT" : "PATCH",
      body: data,
    );
    return _api.parseJson(res);
  }

  /// Delete appointment
  Future<bool> deleteAppointment(int id) async {
    http.Response res = await _api.request(
      "/appointments/$id/",
      method: "DELETE",
    );
    return res.statusCode == 204;
  }
}
