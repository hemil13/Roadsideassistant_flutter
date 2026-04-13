import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  /// Makes a POST request to the given URL with the given parameters.
  /// Returns the parsed JSON response as a Map.
  static Future<Map<String, dynamic>?> post(
      String url, Map<String, String> params) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        body: params,
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        try {
          return json.decode(response.body) as Map<String, dynamic>;
        } catch (je) {
          print('--- JSON ERROR for $url ---');
          print(response.body);
          print(je);
          return null;
        }
      }
      print('--- HTTP ${response.statusCode} for $url ---');
      return null;
    } catch (e) {
      print('--- NETWORK ERROR for $url ---');
      print(e);
      return null;
    }
  }

  /// Makes a GET request to the given URL.
  /// Returns the parsed JSON response as a Map.
  static Future<Map<String, dynamic>?> get(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
