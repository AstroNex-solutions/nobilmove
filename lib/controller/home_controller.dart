import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:nobilmove_customer/core/class/crud.dart';
import 'package:nobilmove_customer/data/datasource/remote/home_data.dart';
import 'package:nobilmove_customer/view/screen/OrderDetailsUserScreen.dart';

// استيراد الشاشات
import '../view/screen/orders_screen.dart';
import '../view/screen/support_screen.dart';
import '../view/screen/profile_screen.dart';

class HomeController extends GetxController {
  // 3 هو index الصفحة الرئيسية في المصفوفة
  var currentIndex = 3.obs;
  int selectedServiceIndex = 0;
  var notificationCount = 0.obs;
  var ordersCount = 0.obs;
  HomeData homeData = HomeData(Crud());

  final List<Map<String, dynamic>> serviceData = [
    {
      'id': 1,
      'name': 'Furniture Moving',
      'title': "Luxury Furniture Moving".tr,
      'subtitle':
          "Complete professional transportation services with the latest trucks."
              .tr,
      'icon': Icons.local_shipping_rounded,
      'type': 'Furniture',
      'color': const Color(0xFFFF9933),
    },
    {
      'id': 2,
      'name': 'Car Towing',
      'title': "Car rescue and towing".tr,
      'subtitle':
          "Immediate roadside assistance and safe towing of your vehicle.".tr,
      'icon': Icons.build_circle_rounded,
      'type': 'Towing',
      'color': const Color(0xFF0066CC),
    },
    {
      'id': 3,
      'name': 'Pest Control',
      'title': "Pest control and disinfection".tr,
      'subtitle':
          "Protect your home with the latest safe and certified materials.".tr,
      'icon': Icons.bug_report_rounded,
      'type': 'PestControl',
      'color': const Color(0xFF34C759),
    },
  ];

  @override
  void onInit() {
    super.onInit();
    // استدعاء البيانات تلقائياً عند فتح التطبيق
    fetchBadgeCounts();
  }

  // دالة لجلب البيانات من الباكيند
  Future<void> fetchBadgeCounts() async {
    try {
      final response = await homeData.getData();
      print(response['notifications']);
      print(response);
      if (response['success'] == true) {
        notificationCount.value = response['notifications'];
        ordersCount.value = response['orders'];
      } else {
        notificationCount.value = 0;
        ordersCount.value = 0;
      }
    } catch (e) {
      print("Error fetching counts: $e");
    }
  }

  // دالة الصفحات
  List<Widget> getPages(Widget homeBody) {
    return [
      const ProfileScreen(),
      const SupportScreen(),
      const MyOrdersScreen(),
      homeBody,
    ];
  }

  void changeTab(int index) {
    currentIndex.value = index;
    // لا حاجة لـ update() إذا كنت تستخدم Obx في الـ View
  }

  void selectService(int index) {
    selectedServiceIndex = index;
    // الانتقال للصفحة المطلوبة
    Get.to(() => OrderDetailsUserScreen(selectedService: serviceData[index]));
  }
}
