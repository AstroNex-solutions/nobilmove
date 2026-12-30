import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';

class ProviderOrdersController extends GetxController {
  var isLoading = false.obs;
  var orders = <Map<String, dynamic>>[].obs;
  var errorMessage = ''.obs;

  List<Map<String, dynamic>> get activeOrders => orders.where((o) {
        final status = (o['status'] ?? '').toString();
        return status == 'Pending' || status == 'Accepted' || status == 'InProgress';
      }).toList();

  List<Map<String, dynamic>> get historyOrders => orders.where((o) {
        final status = (o['status'] ?? '').toString();
        return status == 'Completed' || status == 'Cancelled';
      }).toList();

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final token = LocalStorage.getToken();

      final response = await http.get(
        Uri.parse(AppLink.providerOrders),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true && result['data'] != null) {
          final List list = result['data'];
          orders.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
        } else if (result is List) {
          orders.assignAll(result.map((e) => Map<String, dynamic>.from(e)).toList());
        }
      } else {
        errorMessage.value = 'failed_to_load_orders'.tr;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateStatus(int orderId, String action) async {
    try {
      final token = LocalStorage.getToken();
      final response = await http.post(
        Uri.parse("${AppLink.server}/providers/orders/$orderId/$action"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        await fetchOrders();
        AppDialogs.showSuccess(message: "Order updated successfully".tr);
        return true;
      } else {
        AppDialogs.showError(message: "Failed to update order status".tr);
        return false;
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
      return false;
    }
  }
}
