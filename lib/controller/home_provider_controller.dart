import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/core/services/EarningsApiService.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';

// استيراد الصفحات
import '../view/screen/provider/provider_orders_screen.dart';
import '../view/screen/provider/provider_earnings_screen.dart';
import '../view/screen/provider/provider_profile_screen.dart';

class HomeProviderController extends GetxController {
  int currentIndex = 3; // نبدأ من الرئيسية (أقصى اليمين)

  var isLoading = false.obs;
  var providerName = ''.obs;
  var monthlyEarnings = 0.0.obs;
  var rating = 0.0.obs;
  var ratingCount = 0.obs;
  var activeOrdersCount = 0.obs;
  var currentOrders = <Map<String, dynamic>>[].obs;
  var unreadNotifications = 0.obs;

  // قائمة الصفحات
  final List<Widget> pages = [
    const ProviderProfileScreen(),  // Index 0
    const ProviderEarningsScreen(), // Index 1
    const ProviderOrdersScreen(),   // Index 2
    const SizedBox(),               // Index 3: Dashboard الرئيسية
  ];

  @override
  void onInit() {
    super.onInit();
    providerName.value = LocalStorage.getName() ?? '';
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      isLoading.value = true;
      final token = LocalStorage.getToken();
      if (token == null || token.isEmpty) return;

      // 1. Fetch Dashboard Stats
      try {
        final dashRes = await http.get(
          Uri.parse(AppLink.providerDashboard),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (dashRes.statusCode == 200) {
          final data = jsonDecode(dashRes.body);
          if (data['provider'] != null) {
            providerName.value = data['provider']['name'] ?? providerName.value;
            rating.value = (data['provider']['rating'] as num?)?.toDouble() ?? 0.0;
            ratingCount.value = (data['provider']['ratingCount'] as num?)?.toInt() ?? 0;
          }
          activeOrdersCount.value = (data['activeOrders'] as num?)?.toInt() ?? 0;
        }
      } catch (e) {
        print("Error fetching provider dashboard: $e");
      }

      // 2. Fetch Wallet / Earnings Data
      try {
        final walletData = await EarningsApiService.fetchWalletData(token);
        monthlyEarnings.value = walletData['balance'] ?? 0.0;
      } catch (e) {
        print("Error fetching wallet earnings: $e");
      }

      // 3. Fetch Active Orders
      try {
        final ordersRes = await http.get(
          Uri.parse(AppLink.providerOrders),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (ordersRes.statusCode == 200) {
          final result = jsonDecode(ordersRes.body);
          List list = [];
          if (result['success'] == true && result['data'] != null) {
            list = result['data'];
          } else if (result is List) {
            list = result;
          }
          final activeList = list
              .map((e) => Map<String, dynamic>.from(e))
              .where((o) =>
                  o['status'] == 'Pending' ||
                  o['status'] == 'Accepted' ||
                  o['status'] == 'InProgress')
              .toList();
          currentOrders.assignAll(activeList);
          activeOrdersCount.value = activeList.length;
        }
      } catch (e) {
        print("Error fetching active orders: $e");
      }

      // 4. Fetch Unread Notifications Count
      try {
        final notifRes = await http.get(
          Uri.parse(AppLink.notificationsUnread),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (notifRes.statusCode == 200) {
          final notifData = jsonDecode(notifRes.body);
          unreadNotifications.value = notifData['unreadCount'] ?? 0;
        }
      } catch (e) {
        print("Error fetching notifications count: $e");
      }

    } catch (e) {
      print("Error in fetchDashboardData: $e");
    } finally {
      isLoading.value = false;
      update();
    }
  }

  void changeTab(int index) {
    currentIndex = index;
    update();
  }
}