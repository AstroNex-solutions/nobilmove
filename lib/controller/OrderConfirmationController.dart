import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/controller/my_orders_controller.dart';
import 'package:nobilmove_customer/core/class/crud.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'dart:convert';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';
// استيراد الخدمات لو كنت تخزن التوكن والـ ID محلياً، أو استبدلها بالطريقة التي تستخدمها
// import 'package:nobilmove_customer/core/services/services.dart'; 

import 'dart:math' as math;

double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
  const double earthRadius = 6371.0;
  double dLat = _toRadians(lat2 - lat1);
  double dLng = _toRadians(lng2 - lng1);

  double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRadians(lat1)) *
          math.cos(_toRadians(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);

  double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

double _toRadians(double degree) {
  return degree * (math.pi / 180);
}

class OrderConfirmationController extends GetxController {
  var isLoading = true.obs;
  final Crud _crud = Crud();
  
  // لتهيئة الخدمات المحلية إذا كنت تحتاج الـ token و userId منها
  // MyServices myServices = Get.find(); 

  var basePrice = 0.0.obs;
  var perKmFee = 0.0.obs; 
  var perFloorFee = 0.0.obs; 
  var serviceFee = 0.0.obs; 

  var deliveryFee = 0.0.obs;
  var floorFee = 0.0.obs;
  var totalPrice = 0.0.obs;

  Future<void> fetchDynamicPricing({
    required int serviceId,
    required String serviceName,
    required Map<String, dynamic> customDetails,
  }) async {
    try {
      isLoading(true);

      final url = Uri.parse("${AppLink.pricing}?serviceId=$serviceId");
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        basePrice.value = double.tryParse(data['basePrice'].toString()) ?? 0.0;
        perKmFee.value = double.tryParse(data['perKmFee'].toString()) ?? 0.0;
        perFloorFee.value = double.tryParse(data['perFloorFee'].toString()) ?? 0.0;
        serviceFee.value = double.tryParse(data['serviceFee'].toString()) ?? 0.0;

        final String serviceType = customDetails['serviceType']?.toString() ?? "";
        final bool isMovingOrTowing = serviceId == 1 ||
            serviceId == 2 ||
            serviceType == 'Furniture' ||
            serviceType == 'Towing' ||
            serviceName.toLowerCase().contains("furniture") ||
            serviceName.toLowerCase().contains("towing") ||
            serviceName.contains("أثاث") ||
            serviceName.contains("سحب");

        if (isMovingOrTowing) {
          double pickupLat = double.tryParse(customDetails['pickupLat'].toString()) ?? 0.0;
          double pickupLng = double.tryParse(customDetails['pickupLng'].toString()) ?? 0.0;
          double dropoffLat = double.tryParse(customDetails['dropoffLat'].toString()) ?? 0.0;
          double dropoffLng = double.tryParse(customDetails['dropoffLng'].toString()) ?? 0.0;

          double calculatedDistance = _calculateDistance(pickupLat, pickupLng, dropoffLat, dropoffLng);

          if (calculatedDistance < 1.0) {
            calculatedDistance = 1.0;
          }

          deliveryFee.value = perKmFee.value * calculatedDistance;

          double floors = double.tryParse(customDetails['floor']?.toString() ?? '0') ?? 0.0;
          floorFee.value = perFloorFee.value * floors;
          serviceFee.value = 0.0;
        } else {
          // PestControl or other area-based service
          double areaSize = double.tryParse(
                customDetails['area']?.toString() ?? '1',
              ) ?? 1.0;

          serviceFee.value = serviceFee.value * areaSize;
          deliveryFee.value = 0.0;
          floorFee.value = 0.0;
        }

        totalPrice.value = basePrice.value + deliveryFee.value + floorFee.value + serviceFee.value;
      } else {
        AppDialogs.showError(message: "Failed to retrieve data from the server".tr);
      }
    } catch (e) {
      AppDialogs.showError(message: e.toString());
    } finally {
      isLoading(false);
    }
  }

  // دالة الـ CRUD المعدلة للتعامل مع الإرسال
  Future<Map<String, dynamic>> _createJsonOrder({
    required String url,
    required final token,
    required Map<String, dynamic> body,
  }) async {
    final result = await _crud.postDataWithAuth(
      linkurl: url,
      data: body,
      token: token,
    );
    return result.fold(
      (error) => {"success": false, "message": error.toString()},
      (data) => {"success": true, "data": data},
    );
  }

  var isSubmitting = false.obs;

  // الدالة الأساسية لإرسال الطلب بعد إصلاح المتغيرات
  Future<bool> submitOrderToBackend(Map<String, dynamic> orderPayload) async {
  try {
    isSubmitting.value = true;
    print("orderPayload : $orderPayload");

    // 1. تفكيك الـ Payload المستلم من الشاشة بشكل آمن
    Map<String, dynamic> details = orderPayload['details'] ?? {};
    Map<String, dynamic> pricing = orderPayload['pricing'] ?? {};
    String serviceType = orderPayload['service']?.toString() ?? "";

    // 2. جلب التوكن ومعرف المستخدم
    final token = LocalStorage.getToken();
    final userId = LocalStorage.getUserId();
    
    Map<String, dynamic> responseResult;

    // 3. التحقق من نوع الخدمة وبناء الـ Body المطلوب بكل دقة
    switch (serviceType) {
      case 'Furniture':
        responseResult = await _createJsonOrder(
          url: AppLink.createOrderFurniture,
          token: token,
          body: {
            "userId": userId,
            "houseSize": details['houseSize'],
            "floor": details['floor'],
            "hasElevator": details['hasElevator'],
            "pickupLat": details['pickupLat'],
            "pickupLng": details['pickupLng'],
            "dropoffLat": details['dropoffLat'],
            "dropoffLng": details['dropoffLng'],
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );
        break;

      case 'Towing':
        responseResult = await _createJsonOrder(
          url: AppLink.createOrderTowing,
          token: token,
          body: {
            "userId": userId,
            "pickupLat": details['pickupLat'],
            "pickupLng": details['pickupLng'],
            "dropoffLat": details['dropoffLat'],
            "dropoffLng": details['dropoffLng'],
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );
        break;

      case 'PestControl':
        responseResult = await _createJsonOrder(
          url: AppLink.createOrderPestControl,
          token: token,
          body: {
            "userId": userId,
            "serviceType": details['pestServiceType']?.toString() ?? "",
            "area": details['area']?.toString() ?? "",
            "total": pricing['total'],
            "delivery": pricing['delivery'],
          },
        );
        break;

      default:
        AppDialogs.showError(message: "undefined".tr);
        return false;
    }

    // 4. في حالة النجاح: تحديث قائمة الطلبات
    if (responseResult['success'] == true) {
      try {
        if (Get.isRegistered<MyOrdersController>()) {
          final orderController = Get.find<MyOrdersController>();
          await orderController.fetchOrders();
        }
      } catch (e) {
        print("نصيحة: لم نتمكن من تحديث الطلبات فوراً لأن الكنترولر غير محقون حالياً: $e");
      }

      return true;
    } else {
      print("Backend Error: ${responseResult['message']}");
      return false;
    }

  } catch (e) {
    print("Error submitting order: $e");
    return false;
  } finally {
    isSubmitting.value = false;
  }
}
}