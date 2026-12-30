import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/view/screen/home_screen.dart';
import '../../../controller/OrderConfirmationController.dart';

class ConfirmOrderUserScreen extends StatefulWidget {
  final Map<String, dynamic> serviceData;
  final Map<String, dynamic> customDetails;

  const ConfirmOrderUserScreen({
    Key? key,
    required this.serviceData,
    required this.customDetails,
  }) : super(key: key);

  @override
  State<ConfirmOrderUserScreen> createState() => _ConfirmOrderUserScreenState();
}

class _ConfirmOrderUserScreenState extends State<ConfirmOrderUserScreen> {
  final OrderConfirmationController controller = Get.put(
    OrderConfirmationController(),
  );

  @override
  void initState() {
    super.initState();
    String serviceName = widget.serviceData['name']?.toString() ?? "";

    controller.fetchDynamicPricing(
      serviceId: widget.serviceData['id'] ?? 1,
      serviceName: serviceName,
      customDetails: widget.customDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    print("serviceData : ${widget.serviceData}");
    print("customDetails : ${widget.customDetails}");
    final Color themeColor =
        widget.serviceData['color'] ?? const Color(0xFF0066CC);
    final String name = widget.serviceData['title']?.toString() ?? "";

    final Map<String, dynamic> orderPayload = {
      "serviceId": widget.serviceData['id'],
      "service": widget.serviceData['type'],
      "details": widget.customDetails,
      "pricing": {
        "base": controller.basePrice.value,
        "delivery": controller.deliveryFee.value,
        "floorFee": controller.floorFee.value,
        "serviceFee": controller.serviceFee.value,
        "total": controller.totalPrice.value,
      },
    };

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFD),
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.8),
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF1D1D1F),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Order and cost confirmation".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1D1D1F),
          ),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: themeColor));
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ======================== ملخص تفاصيل الطلب ========================
                    _buildSectionHeader("Order details (summary)".tr),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.04),
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            "Type of service".tr,
                            widget.serviceData['type'] ?? "undefined".tr,
                            isHeader: true,
                          ),
                          const Divider(height: 24),
                          if (widget.customDetails['serviceType'] ==
                              'Furniture') ...[
                            if (widget.customDetails['pickupLat'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Pickup Location".tr,
                                  "Determined on map".tr,
                                ),
                              ),
                            if (widget.customDetails['dropoffLat'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Drop-off Location".tr,
                                  "Determined on map".tr,
                                ),
                              ),
                            if (widget.customDetails['floor'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Number of floors".tr,
                                  widget.customDetails['floor'].toString(),
                                ),
                              ),
                            if (widget.customDetails['houseSize'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "House Size".tr,
                                  widget.customDetails['houseSize'].toString(),
                                ),
                              ),
                            if (widget.customDetails['hasElevator'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Has Elevator".tr,
                                  widget.customDetails['hasElevator']
                                      .toString(),
                                ),
                              ),
                          ],
                          if (widget.customDetails['serviceType'] ==
                              'Towing') ...[
                            if (widget.customDetails['pickupLat'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Pickup Location".tr,
                                  "Determined on map".tr,
                                ),
                              ),
                            if (widget.customDetails['dropoffLat'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Drop-off Location".tr,
                                  "Determined on map".tr,
                                ),
                              ),
                          ],
                          if (widget.customDetails['serviceType'] ==
                              'PestControl') ...[
                            if (widget.customDetails['pickupLat'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Service Location".tr,
                                  "Determined on map".tr,
                                ),
                              ),
                            if (widget.customDetails['pestServiceType'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Pest Control Type".tr,
                                  widget.customDetails['pestServiceType']
                                      .toString()
                                      .tr,
                                ),
                              ),
                            if (widget.customDetails['area'] != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: _buildDetailRow(
                                  "Total Area".tr,
                                  "${widget.customDetails['area']} ${"Sqm".tr}",
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ======================== تفاصيل الفاتورة الذكية ========================
                    _buildSectionHeader("Price details".tr),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.04),
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildPriceRow(
                            "Basic price for the service".tr,
                            controller.basePrice.value,
                          ),
                          if ((name.contains("Car rescue and towing") ||
                                  name.contains("Luxury Furniture Moving")) &&
                              controller.deliveryFee.value > 0) ...[
                            const SizedBox(height: 14),
                            _buildPriceRow(
                              "Delivery and transportation fees (Per Km)".tr,
                              controller.deliveryFee.value,
                            ),
                          ],
                          if (name.contains("Luxury Furniture Moving") &&
                              controller.floorFee.value > 0) ...[
                            const SizedBox(height: 14),
                            _buildPriceRow(
                              "Fees for floors and levels".tr,
                              controller.floorFee.value,
                            ),
                          ],
                          if (name.contains("Pest control and disinfection") &&
                              controller.serviceFee.value > 0) ...[
                            const SizedBox(height: 14),
                            _buildPriceRow(
                              "Total area coverage fee".tr,
                              controller.serviceFee.value,
                            ),
                          ],
                          const Divider(height: 32),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total Expected Cost".tr,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1D1D1F),
                                ),
                              ),
                              Text(
                                "${controller.totalPrice.value.toStringAsFixed(2)} ${"SAR".tr}",
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: themeColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ======================== زر التأكيد والإرسال المباشر ========================
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Obx(() {
                bool isSubmitting = controller.isSubmitting.value;

                return Container(
                  height: 60,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: isSubmitting
                          ? [Colors.grey, Colors.grey.shade400]
                          : [themeColor, themeColor.withOpacity(0.85)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: isSubmitting
                        ? []
                        : [
                            BoxShadow(
                              color: themeColor.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      // منع الضغط المتكرر أثناء التحميل
                      onTap: isSubmitting
                          ? null
                          : () async {
                              // إرسال الطلب مباشرة للباك إند
                              // 1. تغيير حالة الزرار أو إظهار مؤشر تحميل هنا لو تحب (Loading Indicator)

                              bool success = await controller
                                  .submitOrderToBackend(orderPayload);

                              if (success && context.mounted) {
                                // 2. إظهار رسالة نجاح للمستخدم
                                AppDialogs.showSuccess(
                                  message: "Your request has been successfully submitted!".tr,
                                );

                                // 3. الانتقال للشاشة الرئيسية وحذف كل الصفحات السابقة من الذاكرة
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 400,
                                    ),
                                    pageBuilder: (_, __, ___) =>
                                        const HomeScreen(),
                                    transitionsBuilder:
                                        (_, animation, __, child) =>
                                            FadeTransition(
                                              opacity: animation,
                                              child: child,
                                            ),
                                  ),
                                  (route) =>
                                      false, // هذا السطر يضمن حذف كل الشاشات السابقة
                                );
                              } else if (context.mounted) {
                                // 4. التعامل مع حالة الفشل (اختياري ولكنه مهم)
                                AppDialogs.showError(
                                  message: "Order could not be confirmed".tr,
                                );
                              }
                            },

                      borderRadius: BorderRadius.circular(18),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: isSubmitting
                            ? [
                                const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  "Sending order...".tr,
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ]
                            : [
                                Text(
                                  "Confirm and save the order".tr,
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.assignment_turned_in_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: Color(0xFF86868B),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHeader = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w500,
            color: const Color(0xFF86868B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w800 : FontWeight.w600,
            color: const Color(0xFF1D1D1F),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String title, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1D1D1F),
          ),
        ),
        Text(
          "${value.toStringAsFixed(2)} ${"SAR".tr}",
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1D1D1F),
          ),
        ),
      ],
    );
  }
}
