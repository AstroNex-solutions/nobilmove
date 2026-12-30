import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/view/screen/gust/CreateAccountScreen.dart';
import '../../../controller/OrderConfirmationController.dart';

class ConfirmOrderScreen extends StatefulWidget {
  final Map<String, dynamic> serviceData;
  final Map<String, dynamic> customDetails;

  const ConfirmOrderScreen({
    Key? key,
    required this.serviceData,
    required this.customDetails,
  }) : super(key: key);

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> with SingleTickerProviderStateMixin {
  final OrderConfirmationController controller = Get.put(
    OrderConfirmationController(),
  );

  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    String serviceName = widget.serviceData['name']?.toString() ?? "";

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeController.forward();

    controller.fetchDynamicPricing(
      serviceId: widget.serviceData['id'] ?? 1,
      serviceName: serviceName,
      customDetails: widget.customDetails,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _saveOrderLocally() async {
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final Color themeColor = widget.serviceData['color'] ?? const Color(0xFF0066CC);
    final String name = widget.serviceData['name']?.toString() ?? "";

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFD),
      body: Stack(
        children: [
          // ======================== BACKGROUND BLOBS ========================
          Positioned(
            top: -screenWidth * 0.2,
            right: isRtl ? -screenWidth * 0.2 : null,
            left: isRtl ? null : -screenWidth * 0.2,
            child: Container(
              width: screenWidth * 0.8,
              height: screenWidth * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [themeColor.withOpacity(0.12), themeColor.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -screenWidth * 0.1,
            left: isRtl ? -screenWidth * 0.3 : null,
            right: isRtl ? null : -screenWidth * 0.3,
            child: Container(
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [themeColor.withOpacity(0.08), themeColor.withOpacity(0.0)],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                            color: const Color(0xFF1D1D1F),
                            size: 18,
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Order and cost confirmation".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1D1D1F),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: CircularProgressIndicator(
                                color: themeColor,
                                strokeWidth: 3,
                                backgroundColor: themeColor.withOpacity(0.1),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              "Calculating cost...".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF86868B),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return FadeTransition(
                      opacity: _fadeController,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.05),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: _fadeController,
                          curve: Curves.easeOutCubic,
                        )),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader("Order details (summary)".tr, Icons.receipt_long_rounded, themeColor),
                              _buildReceiptCard(
                                child: Column(
                                  children: [
                                    _buildDetailRow("Type of service".tr, widget.serviceData['name'] ?? "undefined".tr, isHeader: true, themeColor: themeColor),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 12.0),
                                      child: Divider(height: 1, thickness: 1, color: Color(0xFFF5F5F7)),
                                    ),
                                    if (widget.customDetails['serviceType'] == 'Furniture') ...[
                                      if (widget.customDetails['pickupLat'] != null) _buildDetailRow("Pickup Location".tr, "Determined on map".tr),
                                      if (widget.customDetails['dropoffLat'] != null) _buildDetailRow("Drop-off Location".tr, "Determined on map".tr),
                                      if (widget.customDetails['floor'] != null) _buildDetailRow("Number of floors".tr, widget.customDetails['floor'].toString()),
                                      if (widget.customDetails['houseSize'] != null) _buildDetailRow("House Size".tr, widget.customDetails['houseSize'].toString()),
                                      if (widget.customDetails['hasElevator'] != null) _buildDetailRow("Has Elevator".tr, widget.customDetails['hasElevator'].toString()),
                                    ],
                                    if (widget.customDetails['serviceType'] == 'Towing') ...[
                                      if (widget.customDetails['pickupLat'] != null) _buildDetailRow("Pickup Location".tr, "Determined on map".tr),
                                      if (widget.customDetails['dropoffLat'] != null) _buildDetailRow("Drop-off Location".tr, "Determined on map".tr),
                                    ],
                                    if (widget.customDetails['serviceType'] == 'PestControl') ...[
                                      if (widget.customDetails['pickupLat'] != null) _buildDetailRow("Service Location".tr, "Determined on map".tr),
                                      if (widget.customDetails['pestServiceType'] != null) _buildDetailRow("Pest Control Type".tr, widget.customDetails['pestServiceType'].toString().tr),
                                      if (widget.customDetails['area'] != null) _buildDetailRow("Total Area".tr, "${widget.customDetails['area']} ${"Sqm".tr}"),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              _buildSectionHeader("Price details".tr, Icons.payments_rounded, themeColor),
                              _buildReceiptCard(
                                child: Column(
                                  children: [
                                    _buildPriceRow("Basic price for the service".tr, controller.basePrice.value),
                                    if ((name.contains("Car rescue and towing") || name.contains("Luxury Furniture Moving")) && controller.deliveryFee.value > 0)
                                      _buildPriceRow("Delivery and transportation fees (Per Km)".tr, controller.deliveryFee.value),
                                    if (name.contains("Luxury Furniture Moving") && controller.floorFee.value > 0)
                                      _buildPriceRow("Fees for floors and levels".tr, controller.floorFee.value),
                                    if (name.contains("Pest control and disinfection") && controller.serviceFee.value > 0)
                                      _buildPriceRow("Total area coverage fee".tr, controller.serviceFee.value),
                                    
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                                      child: CustomPaint(
                                        painter: DashedLinePainter(),
                                        child: const SizedBox(width: double.infinity, height: 1),
                                      ),
                                    ),
                                    
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Total Expected Cost".tr,
                                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1D1D1F)),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: themeColor.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            "${controller.totalPrice.value.toStringAsFixed(2)} ${"SAR".tr}",
                                            style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w900, color: themeColor),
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
                    );
                  }),
                ),
              ],
            ),
          ),
          
          // ======================== BOTTOM FLOATING ACTION BUTTON ========================
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFFFBFBFD).withOpacity(0.0),
                    const Color(0xFFFBFBFD),
                    const Color(0xFFFBFBFD),
                  ],
                ),
              ),
              child: _AnimatedConfirmButton(
                themeColor: themeColor,
                onPressed: () async {
                  if (controller.isLoading.value) return;
                  HapticFeedback.mediumImpact();
                  await _saveOrderLocally();
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 400),
                        pageBuilder: (_, __, ___) => CreateAccountScreen(
                          orderPayload: {
                            "serviceId": widget.serviceData['id'],
                            "service": widget.serviceData['name'],
                            "details": widget.customDetails,
                            "pricing": {
                              "base": controller.basePrice.value,
                              "delivery": controller.deliveryFee.value,
                              "floorFee": controller.floorFee.value,
                              "serviceFee": controller.serviceFee.value,
                              "total": controller.totalPrice.value,
                            },
                          },
                        ),
                        transitionsBuilder: (_, animation, __, child) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0.0, 0.05),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            )),
                            child: child,
                          ),
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color themeColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: themeColor),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F)),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: child,
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHeader = false, Color? themeColor}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isHeader ? 0 : 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: isHeader ? FontWeight.w700 : FontWeight.w600,
              color: isHeader ? const Color(0xFF1D1D1F) : const Color(0xFF86868B),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: isHeader ? FontWeight.w800 : FontWeight.w700,
              color: isHeader && themeColor != null ? themeColor : const Color(0xFF1D1D1F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String title, double value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF86868B)),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            "${value.toStringAsFixed(2)} ${"SAR".tr}",
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F)),
          ),
        ],
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 5, startX = 0;
    final paint = Paint()
      ..color = const Color(0xFFE5E5EA)
      ..strokeWidth = 1;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _AnimatedConfirmButton extends StatefulWidget {
  final Color themeColor;
  final VoidCallback onPressed;

  const _AnimatedConfirmButton({
    Key? key,
    required this.themeColor,
    required this.onPressed,
  }) : super(key: key);

  @override
  State<_AnimatedConfirmButton> createState() => _AnimatedConfirmButtonState();
}

class _AnimatedConfirmButtonState extends State<_AnimatedConfirmButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [widget.themeColor, widget.themeColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.themeColor.withOpacity(_isPressed ? 0.15 : 0.35),
              blurRadius: _isPressed ? 10 : 20,
              offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Confirm and save the order".tr,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
