import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:nobilmove_customer/core/functions/app_dialogs.dart';

class ProviderProfileService extends GetxService {
  final String baseUrl = 'https://your-api-domain.com/api'; // استبدله برابط الـ API الخاص بك

  // جلب بيانات المزود
  Future<Map<String, dynamic>?> fetchProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/provider/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        AppDialogs.showError(message: 'Failed to retrieve data from the server'.tr);
        return null;
      }
    } catch (e) {
      AppDialogs.showError(message: 'Failed to retrieve data from the server'.tr);
      return null;
    }
  }

  // تحديث بيانات المزود
  Future<bool> updateProfile(String token, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/provider/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}