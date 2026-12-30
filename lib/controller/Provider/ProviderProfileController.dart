import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderEarningsController.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/controller/home_controller.dart';
import 'package:nobilmove_customer/controller/home_provider_controller.dart';
import 'package:nobilmove_customer/controller/my_orders_controller.dart';
import 'package:nobilmove_customer/controller/profile_controller.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/routes.dart';
import 'package:nobilmove_customer/view/screen/support_screen.dart';

class ProviderProfileController extends GetxController {
  // تحويل المتغيرات إلى متغيرة تفاعلية RxString ليعمل Obx بشكل صحيح
  final RxString name = ''.obs;
  final RxString userName = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // جلب البيانات مع توفير قيمة افتراضية في حال كانت null
    name.value = LocalStorage.getName() ?? '';
    userName.value = LocalStorage.getUserName() ?? '';
  }

  void goToSupport() {
    Get.to(() => const SupportScreen());
  }

  Future<void> logout() async {
    await LocalStorage.clear(); // مسح البيانات التخزينية
    name.value = '';
    userName.value = '';

    Get.delete<HomeController>(force: true);
    Get.delete<HomeProviderController>(force: true);
    Get.delete<ProviderOrdersController>(force: true);
    Get.delete<MyOrdersController>(force: true);
    Get.delete<ProviderEarningsController>(force: true);
    Get.delete<ProviderProfileController>(force: true);
    Get.delete<ProfileController>(force: true);

    Get.offAllNamed(AppRoutes.login);
  }

  /// تغيير اللغة وتحديث الواجهة مباشرة
  void changeLanguage(String langCode, String countryCode) {
    Locale locale = Locale(langCode, countryCode);
    Get.updateLocale(locale);
  }

  /// نافذة اختيار اللغة
  void openLanguagePicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'app_language'.tr,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),

            _buildLanguageOption('العربية', 'ar', 'SA'),
            _buildLanguageOption('English', 'en', 'US'),
            _buildLanguageOption('Русский', 'ru', 'RU'),
            _buildLanguageOption('עברית', 'he', 'IL'),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildLanguageOption(String languageName, String langCode, String countryCode) {
    return ListTile(
      title: Text(
        languageName,
        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
      ),
      trailing: Get.locale?.languageCode == langCode
          ? const Icon(Icons.check_circle, color: Color(0xFFF26522))
          : null,
      onTap: () {
        changeLanguage(langCode, countryCode);
        Get.back();
      },
    );
  }
}