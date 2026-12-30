import 'package:get/get.dart';
import 'package:nobilmove_customer/core/class/crud.dart';
import 'package:nobilmove_customer/data/datasource/remote/order_data.dart';

class MyOrdersController extends GetxController {
  // حالات الشاشة
  var isLoading = true.obs;
  var ordersList = <Map<String, dynamic>>[].obs;
  var errorMessage = ''.obs;
  OrderData orderData = OrderData(Crud());
  @override
  void onInit() {
    fetchOrders();
    super.onInit();
  }

  // دالة جلب الطلبات من السيرفر
  Future<void> fetchOrders() async {
    try {
      isLoading(true);
      errorMessage('');

      // استدعاء الـ API (تعدل حسب الـ Service الخاص بك وتمرير الـ Token)
      final response = await orderData.getData();
      print(response['sucess']);
      if (response['sucess'] == true) {
        final List<dynamic> data = response['data'];
        ordersList.assignAll(data.cast<Map<String, dynamic>>());
      } else {
        errorMessage('failed_to_load_orders'.tr);
      }
    } catch (e) {
      errorMessage('Failed to retrieve data from the server'.tr);
    } finally {
      isLoading(false);
    }
  }
}
