import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/functions/auth_session_helper.dart';
import '../../../core/class/crud.dart';
import '../../../core/class/status_request.dart';
import '../../../core/functions/handling_data_controller.dart';
import '../../../data/datasource/remote/auth/login_data.dart';
import '../../routes.dart';

class LoginController extends GetxController {
  late TextEditingController phoneNumber;
  String selectedCountryCode = '+966';

  LoginData loginData = LoginData(Crud());

  StatusRequest statusRequest = StatusRequest.none;

  void setCountryCode(String code) {
    selectedCountryCode = code;
    update();
  }

  @override
  void onInit() {
    phoneNumber = TextEditingController();
    super.onInit();
  }

  login() async {
    final rawPhone = phoneNumber.text.trim();
    if (rawPhone.isEmpty) {
      AppDialogs.showWarning(message: "Please enter your phone number.".tr);
      return;
    }
    if (rawPhone.length != 9) {
      final isAr = Get.locale?.languageCode == 'ar';
      AppDialogs.showWarning(
        message: isAr ? "يجب أن يتكون رقم الهاتف من 9 أرقام" : "Phone number must be 9 digits",
      );
      return;
    }

    final fullPhone = "$selectedCountryCode$rawPhone";
    statusRequest = StatusRequest.loading;
    update();
    var response = await loginData.postData(fullPhone);
    statusRequest = handlingData(response);
    if (StatusRequest.success == statusRequest) {
      final data = response;

      if (data['role'] == 'customer') {
        await AuthSessionHelper.completeLoginSession(data);
      } else {
        // Service providers must verify via SMS OTP before persisting the session.
        FocusManager.instance.primaryFocus?.unfocus();
        Get.toNamed(
          AppRoutes.providerOtp,
          arguments: {
            'phoneNumber': data['user']?['phoneNumber'] ?? fullPhone,
            'userName': data['user']?['userName'] ?? '',
            'loginData': data,
            'otpAlreadySent': data['otpSent'] == true,
          },
        );
      }
    } else {
      AppDialogs.showErrorDialog(
        title: "Login failed".tr,
        message: "Phone number is incorrect".tr,
      );
      statusRequest = StatusRequest.failure;
    }

    update();
  }

  @override
  void onClose() {
    phoneNumber.dispose();
    super.onClose();
  }
}
