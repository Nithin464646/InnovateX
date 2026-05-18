import 'dart:convert';
import 'package:http/http.dart' as http;

class AadhaarApiService {
  // TODO: Replace with your actual backend URL (e.g., your Railway URL or Localhost IP)
  final String baseUrl = 'https://innovate-x-production.up.railway.app/api/onboarding';

  Future<Map<String, dynamic>> sendOtp(String aadhaarNumber, String authToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/aadhaar/send-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({'aadhaar_number': aadhaarNumber}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Failed to send OTP');
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String otp, String referenceId, String authToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/aadhaar/verify'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({
        'otp': otp,
        'reference_id': referenceId,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['detail'] ?? 'Verification failed');
    }
  }
}
