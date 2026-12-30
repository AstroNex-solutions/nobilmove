import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/controller/Provider/ProviderEarningsController.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderProfileController.dart';
import 'package:nobilmove_customer/controller/home_controller.dart';
import 'package:nobilmove_customer/controller/home_provider_controller.dart';
import 'package:nobilmove_customer/controller/my_orders_controller.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
import 'package:nobilmove_customer/routes.dart';

class ProfileController extends GetxController {
  // متغيرات تفاعلية لتخزين بيانات المستخدم
  var name = ''.obs;
  var phoneNumber = ''.obs;
  var imageUrl = ''.obs; // تم تغيير الاسم إلى imageUrl ليتوافق مع الـ View
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadLocalUserData();
    fetchProfileData();
  }

  // دالة لجلب البيانات من الـ LocalStorage (الذاكرة المؤقتة)
  void loadLocalUserData() {
    name.value = LocalStorage.getName() ?? "";
    phoneNumber.value = LocalStorage.getPhoneNumber() ?? "";
  }

  // 🔥 [الجديد]: دالة جلب البيانات من الـ API (Endpoint)
  Future<void> fetchProfileData() async {
    try {
      isLoading.value = true;
      String? token = LocalStorage.getToken();

      final response = await http.get(
        Uri.parse(AppLink.profile),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        // تحديث المتغيرات التفاعلية لتنعكس في الشاشة فوراً
        name.value = data['name'] ?? '';
        phoneNumber.value = data['phoneNumber'] ?? '';
        imageUrl.value = data['imageProfile'] ?? '';

        // تحديث التخزين المحلي لضمان بقاء البيانات محدثة دائماً
        await LocalStorage.updateUserData(
          name: name.value,
          userName: data['userName'] ?? '',
        );
      } else {
        AppDialogs.showError(message: "failed_to_load_profile".tr);
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // دالة تغيير لغة التطبيق
  void changeLanguage() {
    Get.updateLocale(Get.locale == const Locale('ar')
        ? const Locale('en')
        : const Locale('ar'));
  }

  // دالة تسجيل الخروج
  Future<void> logout() async {
    await LocalStorage.clear(); // مسح البيانات التخزينية
    name.value = '';
    phoneNumber.value = '';
    imageUrl.value = '';

    Get.delete<HomeController>(force: true);
    Get.delete<HomeProviderController>(force: true);
    Get.delete<ProviderOrdersController>(force: true);
    Get.delete<MyOrdersController>(force: true);
    Get.delete<ProviderEarningsController>(force: true);
    Get.delete<ProviderProfileController>(force: true);
    Get.delete<ProfileController>(force: true);

    Get.offAllNamed(AppRoutes.login);
  }
}