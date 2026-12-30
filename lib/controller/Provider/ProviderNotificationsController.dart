import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/controller/home_provider_controller.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';

class ProviderNotificationsController extends GetxController {
  var isLoading = false.obs;
  var notifications = <Map<String, dynamic>>[].obs;
  var unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      final token = LocalStorage.getToken();

      final response = await http.get(
        Uri.parse(AppLink.notifications),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['data'] != null && result['data'] is List) {
          final List list = result['data'];
          notifications.assignAll(list.map((e) => Map<String, dynamic>.from(e)).toList());
          _updateUnreadCount();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching notifications: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }

  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) => n['isRead'] == false || n['isRead'] == 0).length;
    if (Get.isRegistered<HomeProviderController>()) {
      Get.find<HomeProviderController>().unreadNotifications.value = unreadCount.value;
    }
  }

  Future<void> markAsRead(int notificationId) async {
    try {
      final token = LocalStorage.getToken();
      final index = notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1 && (notifications[index]['isRead'] == false || notifications[index]['isRead'] == 0)) {
        notifications[index]['isRead'] = true;
        notifications.refresh();
        _updateUnreadCount();
      }

      await http.put(
        Uri.parse("${AppLink.notifications}/$notificationId/read"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print("Error marking notification as read: $e");
      }
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final token = LocalStorage.getToken();
      for (var n in notifications) {
        n['isRead'] = true;
      }
      notifications.refresh();
      _updateUnreadCount();

      await http.put(
        Uri.parse("${AppLink.notifications}/read-all"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print("Error marking all notifications as read: $e");
      }
    }
  }
}
