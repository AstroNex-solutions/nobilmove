import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';

class OrderController extends GetxController {
  // تحديد الخدمة الحالية المتلقاة من الصفحة الرئيسية
  late String serviceType;
  late String serviceTitle;

  // إدارة المراحل (المرحلة 1 = true، المرحلة 2 = false)
  var isStepOne = true.obs;

  // متغيرات الخرائط والمواقع
  LatLng? pickupLocation;
  LatLng? dropoffLocation;
  var addressFrom = "جاري تحديد الموقع...".obs;
  var addressTo = "جاري تحديد الموقع...".obs;

  // مدخلات أثاث المنزل
  var houseSize = "Small".obs;
  final floorController = TextEditingController();
  var hasElevator = false.obs;
  final fromCityController = TextEditingController();
  final toCityController = TextEditingController();

  // مدخلات إبادة الحشرات
  final areaController = TextEditingController();
  var pestType = "ComprehensiveControl".obs;

  // متغيرات الحسابات المالية والديناميكية
  var distanceKm = 15.0.obs; // يتم حسابها برمجياً أو إدخالها
  var basePrice = 150.0.obs;
  var deliveryFee = 50.0.obs;
  var floorFee = 0.0.obs;
  var serviceFee = 30.0.obs;

  @override
  void onInit() {
    super.onInit();
    // استقبال نوع الخدمة الممررة من كارد الصفحة الرئيسية
    serviceType = Get.arguments['serviceType'] ?? 'Furniture';
    serviceTitle = Get.arguments['serviceTitle'] ?? 'طلب خدمة';
    calculatePrices(); // حساب أولي
  }

  // دالة لحساب الأسعار بناءً على المعطيات والمرحلة
  void calculatePrices() {
    if (serviceType == 'Furniture') {
      // حساب سعر الأثاث
      int floor = int.tryParse(floorController.text) ?? 0;
      floorFee.value = (!hasElevator.value && floor > 0) ? (floor * 25.0) : 0.0;
      basePrice.value = houseSize.value == 'Small' ? 200.0 : (houseSize.value == 'Medium' ? 350.0 : 500.0);
      deliveryFee.value = distanceKm.value * 3.5;
    } else if (serviceType == 'Towing') {
      // حساب سعر السطحة
      basePrice.value = 120.0;
      deliveryFee.value = distanceKm.value * 4.0;
    } else if (serviceType == 'PestControl') {
      // حساب سعر إبادة الحشرات
      double area = double.tryParse(areaController.text) ?? 0.0;
      basePrice.value = area * 5.0; // 5 ريال لكل متر مثلاً
      serviceFee.value = pestType.value == 'ComprehensiveControl' ? 80.0 : 40.0;
    }
  }

  // الانتقال للمرحلة الثانية بعد التحقق
  void nextStep() {
    calculatePrices();
    isStepOne.value = false;
  }

  // العودة للمرحلة الأولى
  void previousStep() {
    isStepOne.value = true;
  }

  // إرسال الطلب النهائي للسيرفر (Sequelize Backend)
  void submitFinalOrder() {
    Map<String, dynamic> finalPayload = {
      "serviceType": serviceType,
      "status": "Pending",
      "distanceKm": distanceKm.value,
      "pickupLat": pickupLocation?.latitude,
      "pickupLng": pickupLocation?.longitude,
      "dropoffLat": dropoffLocation?.latitude,
      "dropoffLng": dropoffLocation?.longitude,
      "price": basePrice.value + deliveryFee.value + floorFee.value + serviceFee.value,
    };

    if (serviceType == 'Furniture') {
      finalPayload.addAll({
        "houseSize": houseSize.value,
        "floor": int.tryParse(floorController.text) ?? 0,
        "hasElevator": hasElevator.value,
      });
    } else if (serviceType == 'PestControl') {
      finalPayload.addAll({
        "pestServiceType": pestType.value,
        "area": double.tryParse(areaController.text) ?? 0.0,
      });
    }

    print("Sending to Sequelize backend: $finalPayload");
    AppDialogs.showSuccessDialog(
      title: "Your request has been successfully submitted!".tr,
      message: "Congratulations, your account has been registered and your request is now being routed to the nearest available car or service provider in Noble Move.".tr,
    );
  }
}