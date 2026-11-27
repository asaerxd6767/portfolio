import 'dart:convert';

import 'package:http/http.dart' as http;

class ContactService {
  // ⚠️ REPLACE THIS with your actual Formspree endpoint.
  // Get it from https://formspree.io → your form → Integration → "Keep my existing endpoint" / fetch URL
  static const String _endpoint =
      'https://formspree.io/f/mbgoedyg';

  static const Duration _timeout = Duration(seconds: 20);

  /// Sends a contact message and returns [true] when the server accepted it.
  static Future<bool> sendMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'subject': subject,
          'message': message,
          'reply_to': email,
        }),
      ).timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 202;
    } on http.ClientException {
      return false;
    } on FormatException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
