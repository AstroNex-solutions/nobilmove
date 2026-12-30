import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderEarningsController.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderProfileController.dart';
import 'package:nobilmove_customer/controller/home_controller.dart';
import 'package:nobilmove_customer/controller/home_provider_controller.dart';
import 'package:nobilmove_customer/controller/my_orders_controller.dart';
import 'package:nobilmove_customer/controller/profile_controller.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/routes.dart';

/// Shared helper to persist an authenticated session and route by user role.
class AuthSessionHelper {
  static Future<void> completeLoginSession(Map<dynamic, dynamic> data) async {
    final user = data['user'] as Map<dynamic, dynamic>;

    await LocalStorage.setUser(
      token: data['token']?.toString() ?? '',
      userId: (user['id'] as num).toInt(),
      userName: user['userName']?.toString() ?? '',
      phoneNumber: user['phoneNumber']?.toString() ?? '',
      name: user['name']?.toString() ?? '',
      role: data['role']?.toString() ?? 'customer',
    );

    // Unfocus soft keyboard to prevent disposed TextEditingController assertions.
    FocusManager.instance.primaryFocus?.unfocus();

    // Clean feature controllers from any previous session.
    Get.delete<HomeController>(force: true);
    Get.delete<HomeProviderController>(force: true);
    Get.delete<ProviderOrdersController>(force: true);
    Get.delete<MyOrdersController>(force: true);
    Get.delete<ProfileController>(force: true);
    Get.delete<ProviderProfileController>(force: true);
    Get.delete<ProviderEarningsController>(force: true);

    if (data['role'] == 'customer') {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.homeProvider);
    }
  }
}
