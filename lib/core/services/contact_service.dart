import 'dart:convert';

import 'package:http/http.dart' as http;

/// Service that sends contact form messages to an email inbox via Formspree.
///
/// Setup (one-time, free):
/// 1. Go to https://formspree.io and create a free account.
/// 2. Create a new form and set the email address to receive submissions
///    (e.g. grandface205@gmail.com).
/// 3. Copy your form endpoint URL (looks like: https://formspree.io/f/xyzabc)
/// 4. Paste it below in [_endpoint].
///
/// The "reply-to" address is set to the visitor's email so you can reply
/// directly from your inbox. Submissions arrive at grandface205@gmail.com.
class ContactService {
  // ⚠️ REPLACE THIS with your actual Formspree endpoint.
  // Get it from https://formspree.io → your form → Integration → "Keep my existing endpoint" / fetch URL
  static const String _endpoint =
      'https://formspree.io/f/YOUR_FORM_ID_HERE';

  static const Duration _timeout = Duration(seconds: 20);

  /// Sends a contact message and returns [true] when the server accepted it.
  static Future<bool> sendMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    // Guard against the placeholder endpoint.
    if (_endpoint.contains('YOUR_FORM_ID_HERE')) {
      // In development, simulate success so the UI flow can be tested.
      await Future.delayed(const Duration(seconds: 1));
      return true;
    }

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
          // You can also add a custom 'from' field if your Formspree plan supports it.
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
