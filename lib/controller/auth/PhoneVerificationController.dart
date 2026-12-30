import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import '../../../core/class/status_request.dart';

class PhoneVerificationController extends GetxController {
  static const platform = MethodChannel('com.nobilmove.app/pnv');

  StatusRequest statusRequest = StatusRequest.none;
  String? verifiedPhone;
  String? firebaseToken;

  @override
  void onInit() {
    super.onInit();
    initTestSession("Ae0iMNfLP0u373SXO_He3d5pqE4isFGrDu8kNy7dJOZxbDFM7hD3I2BGAyiPx8RkbCUoqXqKuYtdSHXBur9v6PzixvW1V_a6mjb17GwKHnnsNhuIEzPmqYWlYqMe3XAHBNDrE4UlOLAynQmDPvc6xXBq");
  }

  Future<void> initTestSession(String testToken) async {
    try {
      await platform.invokeMethod('initTestSession', {'token': testToken});
    } on PlatformException catch (e) {
      print("Error initializing test session: ${e.message}");
    }
  }

  Future<void> startPhoneVerification() async {
    statusRequest = StatusRequest.loading;
    update();

    try {
      // 1. التحقق من دعم الجهاز للـ PNV
      final bool isSupported = await platform.invokeMethod('checkSupport');

      if (isSupported) {
        // 2. بدء عملية التحقق ورصد الموافقة
        final Map<dynamic, dynamic>? result =
            await platform.invokeMethod('verifyPhone');

        if (result != null) {
          verifiedPhone = result['phoneNumber'];
          firebaseToken = result['token'];
          
          statusRequest = StatusRequest.success;
          update();

          // التوجيه إلى الصفحة الرئيسية بعد نجاح التحقق
          Get.offAllNamed('/home'); // استبدل باسم مسار الصفحة الرئيسية لديك
        }
      } else {
        statusRequest = StatusRequest.failure;
        update();
        AppDialogs.showWarning(message: "هذا الجهاز أو الشريحة لا تدعم التحقق السريع، يُرجى استخدام SMS.");
      }
    } on PlatformException catch (e) {
      statusRequest = StatusRequest.failure;
      update();
      print(e.message);
      AppDialogs.showError(message: e.message ?? "حدث خطأ غير متوقع");
    }
  }
}