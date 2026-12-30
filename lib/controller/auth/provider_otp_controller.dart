import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/core/class/status_request.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/functions/auth_session_helper.dart';
import 'package:nobilmove_customer/data/datasource/remote/auth/provider_otp_data.dart';

/// Controller managing Twilio SMS OTP verification for service provider login.
class ProviderOtpController extends GetxController {
  static const int otpLength = 6;
  static const int resendCooldownSeconds = 60;

  final ProviderOtpData _otpData = ProviderOtpData();

  late final List<TextEditingController> digitControllers;
  late final List<FocusNode> digitFocusNodes;

  StatusRequest statusRequest = StatusRequest.none;
  bool isSendingOtp = false;
  int remainingSeconds = resendCooldownSeconds;
  Timer? _resendTimer;

  String phoneNumber = '';
  String? userName;
  Map<String, dynamic>? pendingLoginData;

  bool get canResend => remainingSeconds == 0 && !isSendingOtp;

  String get otpCode => digitControllers.map((c) => c.text.trim()).join();

  String get maskedPhone {
    if (phoneNumber.length <= 4) return phoneNumber;
    final visibleEnd = phoneNumber.substring(phoneNumber.length - 4);
    final hiddenLength = phoneNumber.length - 4;
    return '${'*' * hiddenLength}$visibleEnd';
  }

  @override
  void onInit() {
    super.onInit();
    digitControllers = List.generate(otpLength, (_) => TextEditingController());
    digitFocusNodes = List.generate(otpLength, (_) => FocusNode());

    final args = Get.arguments;
    bool otpAlreadySent = false;
    if (args is Map) {
      phoneNumber = args['phoneNumber']?.toString() ?? '';
      userName = args['userName']?.toString();
      if (args['loginData'] is Map) {
        pendingLoginData = Map<String, dynamic>.from(args['loginData'] as Map);
      }
      otpAlreadySent = args['otpAlreadySent'] == true;
    }

    if (otpAlreadySent) {
      _startResendTimer();
    } else if (phoneNumber.isNotEmpty) {
      sendOtp(initial: true);
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    remainingSeconds = resendCooldownSeconds;
    update();

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 1) {
        remainingSeconds = 0;
        timer.cancel();
      } else {
        remainingSeconds--;
      }
      update();
    });
  }

  /// Handles single-digit input, paste of a full 6-digit code, and focus advancement.
  void onDigitChanged(int index, String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.length > 1) {
      // Handle pasted OTP code across boxes.
      for (int i = 0; i < otpLength; i++) {
        digitControllers[i].text = i < digitsOnly.length ? digitsOnly[i] : '';
      }
      final targetIndex =
          digitsOnly.length >= otpLength ? otpLength - 1 : digitsOnly.length;
      digitFocusNodes[targetIndex].requestFocus();
      update();
      if (otpCode.length == otpLength) {
        verifyOtp();
      }
      return;
    }

    if (digitsOnly.isEmpty) {
      digitControllers[index].clear();
      if (index > 0) {
        digitFocusNodes[index - 1].requestFocus();
      }
      update();
      return;
    }

    digitControllers[index].text = digitsOnly;
    digitControllers[index].selection = const TextSelection.collapsed(offset: 1);

    if (index < otpLength - 1) {
      digitFocusNodes[index + 1].requestFocus();
    } else {
      digitFocusNodes[index].unfocus();
      if (otpCode.length == otpLength) {
        verifyOtp();
      }
    }
    update();
  }

  Future<void> sendOtp({bool initial = false}) async {
    if (phoneNumber.isEmpty) {
      AppDialogs.showError(message: 'otp_missing_phone'.tr);
      return;
    }

    isSendingOtp = true;
    update();

    final result = await _otpData.sendOtp(
      phoneNumber: phoneNumber,
      userName: userName,
    );

    isSendingOtp = false;

    result.fold(
      (error) {
        update();
        AppDialogs.showError(message: error);
      },
      (_) {
        _startResendTimer();
        if (!initial) {
          AppDialogs.showSuccess(message: 'otp_resent_success'.tr);
        }
      },
    );
  }

  Future<void> verifyOtp() async {
    final code = otpCode;
    if (code.length < otpLength) {
      AppDialogs.showWarning(message: 'otp_enter_full_code'.tr);
      return;
    }
    if (statusRequest == StatusRequest.loading) return;

    statusRequest = StatusRequest.loading;
    update();

    final result = await _otpData.verifyOtp(
      phoneNumber: phoneNumber,
      otp: code,
      userName: userName,
    );

    await result.fold(
      (error) async {
        statusRequest = StatusRequest.failure;
        for (final controller in digitControllers) {
          controller.clear();
        }
        digitFocusNodes.first.requestFocus();
        update();
        AppDialogs.showErrorDialog(
          title: 'otp_verification_failed'.tr,
          message: error,
        );
      },
      (response) async {
        final sessionPayload = _resolveSessionPayload(response);
        if (sessionPayload == null) {
          statusRequest = StatusRequest.failure;
          update();
          AppDialogs.showErrorDialog(
            title: 'otp_verification_failed'.tr,
            message: 'otp_session_missing'.tr,
          );
          return;
        }

        statusRequest = StatusRequest.success;
        update();
        await AuthSessionHelper.completeLoginSession(sessionPayload);
      },
    );
  }

  /// Prefers token/user returned by verify-otp, falling back to pending login data if needed.
  Map<String, dynamic>? _resolveSessionPayload(Map<String, dynamic> verifyResponse) {
    final merged = <String, dynamic>{
      if (pendingLoginData != null) ...pendingLoginData!,
      ...verifyResponse,
    };

    if (merged['token'] != null &&
        merged['token'].toString().isNotEmpty &&
        merged['user'] is Map) {
      return merged;
    }
    return null;
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    for (final controller in digitControllers) {
      controller.dispose();
    }
    for (final node in digitFocusNodes) {
      node.dispose();
    }
    super.onClose();
  }
}
