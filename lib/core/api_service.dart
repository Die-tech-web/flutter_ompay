import 'dart:convert';
import 'package:http/http.dart' as http;
import 'base_url.dart';

class ApiService {
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static String? getToken() {
    return _token;
  }

  static void clearToken() {
    _token = null;
  }

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('${BaseUrl.api}$endpoint');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Erreur HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('${BaseUrl.api}$endpoint');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(data),
      );

      // Try to decode the response body; for non-200 statuses we return the decoded
      // body so callers (services) can inspect the error payload (validation errors, etc.).
      final decoded = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return decoded;
      } else {
        // Return error payload to the caller instead of throwing so services can parse it.
        return decoded;
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
}