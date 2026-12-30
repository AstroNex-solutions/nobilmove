import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/controller/OrderController.dart';

class OrderProcessScreen extends StatelessWidget {
  const OrderProcessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OrderController());
    const Color brandColor = Color(0xFFF26522);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(controller.serviceTitle, 
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'Cairo', fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () {
            if (!controller.isStepOne.value) {
              controller.previousStep();
            } else {
              Get.back();
            }
          },
        ),
      ),
      body: Obx(() {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: controller.isStepOne.value 
              ? _buildStepOne(controller, brandColor) 
              : _buildStepTwo(controller, brandColor),
        );
      }),
    );
  }

  // ==========================================
  // --- المـرحـلـة الأولى: إدخال البيانات والخرائط ---
  // ==========================================
  Widget _buildStepOne(OrderController controller, Color brandColor) {
    return ListView(
      key: const ValueKey("StepOne"),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        // شريط تقدم المراحل الاحترافي
        _buildStepIndicator(isStepOne: true, brandColor: brandColor),
        const SizedBox(height: 25),

        // --- أثاث المنزل: الحقول الخاصة به ---
        if (controller.serviceType == 'Furniture') ...[
          _buildInputField(hint: "نقل من مدينة", icon: Icons.location_city, controller: controller.fromCityController),
          const SizedBox(height: 12),
          _buildInputField(hint: "نقل إلى مدينة", icon: Icons.store_mall_directory_outlined, controller: controller.toCityController),
          const SizedBox(height: 12),
          _buildDropdownField(
            value: controller.houseSize.value,
            items: const ['Small', 'Medium', 'Large'],
            hint: "حجم المنزل",
            onChanged: (val) => controller.houseSize.value = val!,
          ),
          const SizedBox(height: 12),
          _buildInputField(hint: "الدور / الطابق", icon: Icons.layers_outlined, controller: controller.floorController, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _buildSwitchTile(title: "المصعد متوفر في المبنى؟", value: controller.hasElevator.value, onChanged: (val) => controller.hasElevator.value = val),
        ],

        // --- مكافحة الحشرات: الحقول الخاصة به ---
        if (controller.serviceType == 'PestControl') ...[
          _buildInputField(hint: "المساحة المراد رشها (متر مربع)", icon: Icons.square_foot, controller: controller.areaController, keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          _buildDropdownField(
            value: controller.pestType.value,
            items: const ['Insects', 'Rodents', 'Mice', 'ComprehensiveControl'],
            hint: "نوع خدمة مكافحة الحشرات",
            onChanged: (val) => controller.pestType.value = val!,
          ),
        ],

        const SizedBox(height: 20),
        _buildSectionTitle("تحديد الموقع على الخريطة"),
        const SizedBox(height: 12),

        // --- ويدجت الخريطة الاحترافي التفاعلي المختصر ---
        Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200, width: 1.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(target: LatLng(24.7136, 46.6753), zoom: 11),
              myLocationButtonEnabled: true,
              myLocationEnabled: true,
              zoomControlsEnabled: false,
              onTap: (latLng) {
                // حفظ الموقع الذي ضغط عليه المستخدم برمجياً
                controller.pickupLocation = latLng;
                controller.addressFrom.value = "تم تحديد الموقع المختار بنجاح بنقاط جي بي إس";
              },
            ),
          ),
        ),
        const SizedBox(height: 30),

        ElevatedButton(
          onPressed: () => controller.nextStep(),
          style: ElevatedButton.styleFrom(
            backgroundColor: brandColor,
            minimumSize: const Size(double.infinity, 54),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Text("next_step".tr, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  // ==========================================
  // --- المـرحـلـة الثانـية: الفاتورة ومراجعة الطلب ---
  // ==========================================
  Widget _buildStepTwo(OrderController controller, Color brandColor) {
    return ListView(
      key: const ValueKey("StepTwo"),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        _buildStepIndicator(isStepOne: false, brandColor: brandColor),
        const SizedBox(height: 25),

        // 1. بطاقة تفاصيل الطلب (تم تجميعها هندسياً كما طلبت بالظبط)
        _buildSectionTitle("تفاصيل الطلب الملخصة"),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              _buildReviewRow("نوع الخدمة:", controller.serviceTitle),
              if (controller.serviceType == 'Furniture') ...[
                _buildReviewRow("من مدينة:", controller.fromCityController.text),
                _buildReviewRow("إلى مدينة:", controller.toCityController.text),
                _buildReviewRow("حجم المنزل:", controller.houseSize.value),
                _buildReviewRow("الدور الحالي:", controller.floorController.text),
                _buildReviewRow("حالة المصعد:", controller.hasElevator.value ? "متوفر" : "غير متوفر"),
              ],
              if (controller.serviceType == 'PestControl') ...[
                _buildReviewRow("نوع الرش:", controller.pestType.value),
                _buildReviewRow("المساحة الإجمالية:", "${controller.areaController.text} م²"),
              ],
              _buildReviewRow("الموقع الجغرافي:", "موقع مخصص ومؤمن على الخريطة"),
              _buildReviewRow("المسافة المحسوبة:", "${controller.distanceKm.value} كم"),
            ],
          ),
        ),
        const SizedBox(height: 25),

        // 2. بطاقة تفاصيل السعر (الفاتورة المفصلة بناءً على نوع الخدمة والموديل)
        _buildSectionTitle("تفاصيل الفاتورة وحساب السعر"),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100, width: 2),
          ),
          child: Column(
            children: [
              _buildReviewRow("السعر الأساسي للخدمة:", "${controller.basePrice.value} ر.س"),
              if (controller.serviceType == 'Furniture')
                _buildReviewRow("رسوم الدور (بدون مصعد):", "${controller.floorFee.value} ر.س"),
              if (controller.serviceType == 'PestControl')
                _buildReviewRow("رسوم المواد والمعدات:", "${controller.serviceFee.value} ر.س"),
              _buildReviewRow("رسوم التوصيل والمسافة:", "${controller.deliveryFee.value} ر.س"),
              const Divider(height: 24, thickness: 1),
              _buildReviewRow(
                "الإجمالي النهائي:",
                "${controller.basePrice.value + controller.deliveryFee.value + controller.floorFee.value + controller.serviceFee.value} ر.س",
                isTotal: true,
                color: brandColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),

        // أزرار التحكم بالمرحلة النهائية
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.previousStep(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  side: BorderSide(color: brandColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("edit_data".tr, style: TextStyle(fontFamily: 'Cairo', color: brandColor, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => controller.submitFinalOrder(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("confirm_and_create_order".tr, style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // --- المكونات المساعدة للـ UI والتصميم النظيف ---
  // ==========================================

  Widget _buildStepIndicator({required bool isStepOne, required Color brandColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _indicatorBubble(step: "2", label: "الفاتورة والتأكيد", isActive: !isStepOne, brandColor: brandColor),
        Container(width: 50, height: 2, color: isStepOne ? Colors.grey.shade300 : brandColor),
        _indicatorBubble(step: "1", label: "تفاصيل البيانات", isActive: isStepOne, brandColor: brandColor),
      ],
    );
  }

  Widget _indicatorBubble({required String step, required String label, required bool isActive, required Color brandColor}) {
    return Column(
      children: [
        Container(
          width: 35, height: 35,
          decoration: BoxDecoration(shape: BoxShape.circle, color: isActive ? brandColor : Colors.grey.shade200),
          alignment: Alignment.center,
          child: Text(step, style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: isActive ? Colors.black : Colors.grey)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2D2D2D)), textAlign: TextAlign.right);
  }

  Widget _buildInputField({required String hint, required IconData icon, required TextEditingController controller, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13, fontFamily: 'Cairo'),
        prefixIcon: Icon(icon, color: Colors.grey.shade400, size: 20),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color.fromARGB(255, 248, 249, 250))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color.fromARGB(255, 248, 249, 250))),
      ),
    );
  }

  Widget _buildDropdownField({required String value, required List<String> items, required String hint, transform, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items.map((String item) => DropdownMenuItem<String>(value: item, child: Align(alignment: Alignment.centerRight, child: Text(item, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14))))).toList(),
          onChanged: onChanged,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({required String title, required bool value, required ValueChanged<bool> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Switch.adaptive(value: value, onChanged: onChanged, activeColor: const Color(0xFFF26522)),
          Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String title, String value, {bool isTotal = false, Color color = Colors.black87}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: isTotal ? 16 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.w600, color: color)),
          Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: isTotal ? 15 : 13, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}