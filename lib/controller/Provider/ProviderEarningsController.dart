import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/services/EarningsApiService.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/model/transaction_model.dart';
import 'package:nobilmove_customer/view/widget/withdrawal_bottom_sheet.dart';

class ProviderEarningsController extends GetxController {
  var availableBalance = 0.0.obs;
  var transactionsList = <TransactionModel>[].obs;
  
  var isLoading = true.obs;
  var isSubmitting = false.obs;

  final amountController = TextEditingController();
  final ibanController = TextEditingController();

  // افترضنا وجود التوكن الخاص بالمستخدم المسجل
  var userToken = LocalStorage.getToken(); 

  @override
  void onInit() {
    super.onInit();
    getWalletData();
  }

  // جلب البيانات عند فتح الشاشة
  Future<void> getWalletData() async {
    try {
      isLoading(true);
      var data = await EarningsApiService.fetchWalletData(userToken);
      availableBalance.value = data['balance'];
      transactionsList.assignAll(data['transactions']);
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isLoading(false);
    }
  }

  // إرسال طلب السحب للباك إند
  Future<void> submitWithdrawal() async {
    double? enteredAmount = double.tryParse(amountController.text);

    if (enteredAmount == null || enteredAmount <= 0) {
      AppDialogs.showWarning(message: "invalid_amount_error".tr);
      return;
    }

    if (enteredAmount > availableBalance.value) {
      AppDialogs.showWarning(message: "exceed_balance_error".tr);
      return;
    }

    if (ibanController.text.trim().isEmpty) {
      AppDialogs.showWarning(message: "enter_iban_error".tr);
      return;
    }

    try {
      isSubmitting(true);
      bool isSuccess = await EarningsApiService.requestWithdrawal(
        token: userToken,
        amount: enteredAmount,
        iban: ibanController.text.trim(),
      );

      if (isSuccess) {
        Get.back(); // إغلاق النافذة
        AppDialogs.showSuccessDialog(
          title: "success".tr,
          message: "withdraw_success_msg".tr,
        );
        // تحديث البيانات مجدداً بعد السحب
        getWalletData();
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isSubmitting(false);
    }
  }

  void openWithdrawDialog() {
    amountController.clear();
    ibanController.clear();

    if (Get.context != null) {
      Get.bottomSheet(
        WithdrawalBottomSheet(controller: this),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    ibanController.dispose();
    super.onClose();
  }
}