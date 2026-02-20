import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> get(String url) async {
    try {
      final response = await _client.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        throw ApiException('The requested resource was not found.');
      } else if (response.statusCode == 500) {
        throw ApiException('Server error. Please try again later.');
      } else {
        throw ApiException(
            'Something went wrong. (Status: ${response.statusCode})');
      }
    } on SocketException {
      throw ApiException(
        'Unable to connect to server.\nPlease check your internet connection and ensure the server is running.',
      );
    } on HttpException {
      throw ApiException('Could not reach the server. Please try again.');
    } on FormatException {
      throw ApiException('Received an invalid response from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('An unexpected error occurred. Please try again.');
    }
  }

  void dispose() {
    _client.close();
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
