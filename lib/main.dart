import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/locale_controller.dart';
import 'package:nobilmove_customer/core/localization/translation.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/core/theme/app_theme.dart';
import 'package:nobilmove_customer/routes.dart';

import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final GoogleMapsFlutterPlatform mapsPlatform = GoogleMapsFlutterPlatform.instance;
  if (mapsPlatform is GoogleMapsFlutterAndroid) {
    mapsPlatform.useAndroidViewSurface = true;
  } 

  await LocalStorage.init(); 

  final LocaleController localeController = Get.put(LocaleController());

  String startRoute = localeController.checkInitialRoute();

  runApp(AtelierApp(initialRoute: startRoute));
}

class AtelierApp extends StatelessWidget {
  final String initialRoute;

  const AtelierApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    LocaleController localeController = Get.find();

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NobilMove',
      translations: MyTranslations(),
      locale: localeController.initialLocale,
      initialRoute: initialRoute,
      routes: AppRoutes.routes,
      theme: AppTheme.lightTheme,
    );
  }
}