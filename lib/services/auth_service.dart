import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _loginUrl = 'https://civilstudyiq.shop/api/loginemployee';

  Future<Map<String, dynamic>> login(
    String emailOrEmployeeId,
    String password,
  ) async {
    final url = Uri.parse(_loginUrl);

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': emailOrEmployeeId, 'password': password}),
      );

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data.containsKey('token') &&
          data.containsKey('user')) {
        final String token = data['token'];
        final int userId = data['user']['id'];
        final String? employeeName = data['user']?['name'];
        final String? designation = data['user']?['designation']; // ✅ NEW

        // ✅ Save user_id, token, employee_name, designation
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', userId);
        await prefs.setInt('employee_id', userId); // ✅ Add this line
        await prefs.setString('token', token);
        await prefs.setString('employee_name', employeeName ?? '');
        await prefs.setString('designation', designation ?? ''); // ✅ NEW

        return {
          'success': true,
          'message': data['message'] ?? 'Login successful.',
          'token': token,
          'user_id': userId,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed.',
          'errors': data['errors'] ?? {},
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Login exception: $e'};
    }
  }
}
