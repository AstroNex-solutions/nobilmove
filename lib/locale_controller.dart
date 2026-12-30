import 'package:nobilmove_customer/core/services/local_storage.dart';
import './routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocaleController extends GetxController {
  Locale? initialLocale;

  @override
  void onInit() {
    super.onInit();
    getSavedLocale();
  }

  void getSavedLocale() {
    String? sharedPrefLang = LocalStorage.getLanguage();

    if (sharedPrefLang != null && sharedPrefLang.isNotEmpty) {
      initialLocale = Locale(sharedPrefLang);
    } else {
      // إذا لم تكن هناك لغة محفوظة، نستخدم لغة الجهاز
      initialLocale = Locale(Get.deviceLocale?.languageCode ?? 'ar');
    }
    update();
  }

  Future<void> changeLang(String langCode) async {
    Locale locale = Locale(langCode);
    
    // حفظ اللغة في الاستورج الموحد
    await LocalStorage.updateLanguage(langCode);
    
    // تحديث لغة التطبيق عبر GetX
    Get.updateLocale(locale);

    // التوجيه بناءً على وجود التوكن
    String? token = LocalStorage.getToken();

    if (token != null && token.isNotEmpty) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.selectType);
    }
  }

  String checkInitialRoute() {
    String? lang = LocalStorage.getLanguage();
    String? token = LocalStorage.getToken();
    String? role = LocalStorage.getRole();

    if (lang == null) {
      return AppRoutes.language;
    }

    if (token != null && token.isNotEmpty) {
      if (role=='provider') {
        return AppRoutes.homeProvider;
      }else{
      return AppRoutes.home;
      }
    } else {
      return AppRoutes.selectType;
    }
  }
}