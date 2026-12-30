import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/controller/my_orders_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;

  // Unified Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFFBFBFD);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MyOrdersController controller = Get.put(MyOrdersController());
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: brandSurface.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(
          "my_orders".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: Stack(
        children: [
          // ======================== BACKGROUND BLOBS ========================
          Positioned(
            top: -screenWidth * 0.1,
            right: isRtl ? -screenWidth * 0.2 : null,
            left: isRtl ? null : -screenWidth * 0.2,
            child: Container(
              width: screenWidth * 0.8,
              height: screenWidth * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [brandBlue.withOpacity(0.12), brandBlue.withOpacity(0.0)],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: screenWidth * 0.1,
            left: isRtl ? -screenWidth * 0.3 : null,
            right: isRtl ? null : -screenWidth * 0.3,
            child: Container(
              width: screenWidth * 0.9,
              height: screenWidth * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [brandOrange.withOpacity(0.12), brandOrange.withOpacity(0.0)],
                ),
              ),
            ),
          ),

          Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: brandBlue),
              );
            }

            if (controller.errorMessage.isNotEmpty) {
              return Center(
                child: Text(
                  controller.errorMessage.value.tr,
                  style: const TextStyle(fontFamily: 'Cairo', color: Colors.red, fontSize: 16),
                ),
              );
            }

            if (controller.ordersList.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () => controller.fetchOrders(),
              color: brandBlue,
              backgroundColor: Colors.white,
              child: FadeTransition(
                opacity: _fadeController,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.05),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _fadeController,
                    curve: Curves.easeOutCubic,
                  )),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    itemCount: controller.ordersList.length,
                    itemBuilder: (context, index) {
                      final order = controller.ordersList[index];
                      return _AnimatedOrderCard(
                        order: order,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _showOrderDetailsBottomSheet(context, order);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return FadeTransition(
      opacity: _fadeController,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: brandBlue.withOpacity(0.1), blurRadius: 40, offset: const Offset(0, 15))
                ],
              ),
              child: const Icon(
                Icons.inventory_2_rounded,
                size: 80,
                color: brandMuted,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "no_current_orders".tr,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: brandDarkText,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "You don't have any active orders right now.\nRequest a service to get started.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                color: brandMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetailsBottomSheet(BuildContext context, Map<String, dynamic> order) {
    double? price = order['total'] != null ? double.tryParse(order['total'].toString()) : null;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: brandSurface,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 40, offset: Offset(0, -10)),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${"order_details".tr} #${order['id']}",
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: brandDarkText,
                        letterSpacing: -0.5,
                      ),
                    ),
                    _buildStatusChip(order['status'] ?? 'Pending'),
                  ],
                ),
                const SizedBox(height: 24),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
                    ],
                    border: Border.all(color: Colors.black.withOpacity(0.04)),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow("service_type".tr, _getServiceTitle(order['serviceType'] ?? '')),
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
                      _buildDetailRow("service_cost".tr, price != null ? "$price ${"sar".tr}" : "under_pricing".tr, isHighlight: true),
                      if (order['distanceKm'] != null) ...[
                        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
                        _buildDetailRow("total_distance".tr, "${order['distanceKm']} ${"km".tr}"),
                      ],
                      const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
                      _buildDetailRow("provider_number".tr, order['providerId'] != null ? "#${order['providerId']}" : "not_accepted_yet".tr),
                    ],
                  ),
                ),
                
                if (order['pickupLat'] != null) ...[
                  const SizedBox(height: 24),
                  Text(
                    "service_location".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: brandDarkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.black.withOpacity(0.05)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: FutureBuilder(
                        future: Future.delayed(const Duration(milliseconds: 350)),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator(color: brandBlue));
                          }
                          LatLng? pickupLatLng = order['pickupLat'] != null
                              ? LatLng(double.parse(order['pickupLat'].toString()), double.parse(order['pickupLng'].toString()))
                              : null;

                          LatLng? dropoffLatLng = order['dropoffLat'] != null
                              ? LatLng(double.parse(order['dropoffLat'].toString()), double.parse(order['dropoffLng'].toString()))
                              : null;

                          Set<Polyline> polylines = {};
                          if (pickupLatLng != null && dropoffLatLng != null) {
                            polylines.add(
                              Polyline(
                                polylineId: PolylineId('route_${order['id']}'),
                                points: [pickupLatLng, dropoffLatLng],
                                color: brandBlue,
                                width: 5,
                                geodesic: true,
                              ),
                            );
                          }

                          return GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: pickupLatLng ?? const LatLng(0, 0),
                              zoom: 14.0,
                            ),
                            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                            },
                            zoomGesturesEnabled: true,
                            scrollGesturesEnabled: true,
                            rotateGesturesEnabled: true,
                            tiltGesturesEnabled: true,
                            zoomControlsEnabled: false,
                            myLocationButtonEnabled: false,
                            polylines: polylines,            
                            onMapCreated: (GoogleMapController mapController) {
                              if (pickupLatLng != null && dropoffLatLng != null) {
                                Future.delayed(const Duration(milliseconds: 500), () {
                                  mapController.animateCamera(
                                    CameraUpdate.newLatLngBounds(
                                      LatLngBounds(
                                        southwest: LatLng(
                                          pickupLatLng.latitude < dropoffLatLng.latitude ? pickupLatLng.latitude : dropoffLatLng.latitude,
                                          pickupLatLng.longitude < dropoffLatLng.longitude ? pickupLatLng.longitude : dropoffLatLng.longitude,
                                        ),
                                        northeast: LatLng(
                                          pickupLatLng.latitude > dropoffLatLng.latitude ? pickupLatLng.latitude : dropoffLatLng.latitude,
                                          pickupLatLng.longitude > dropoffLatLng.longitude ? pickupLatLng.longitude : dropoffLatLng.longitude,
                                        ),
                                      ),
                                      50, 
                                    ),
                                  );
                                });
                              }
                            },
                            markers: {
                              if (pickupLatLng != null)
                                Marker(
                                  markerId: MarkerId('pickup_${order['id']}'),
                                  position: pickupLatLng,
                                  infoWindow: InfoWindow(title: "service_location".tr),
                                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                                ),
                              if (dropoffLatLng != null)
                                Marker(
                                  markerId: MarkerId('dropoff_${order['id']}'),
                                  position: dropoffLatLng,
                                  infoWindow: InfoWindow(title: "delivery_location".tr), 
                                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                                ),
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
                
                if (order['serviceType'] == 'Furniture' || order['serviceType'] == 'PestControl') ...[
                  const SizedBox(height: 24),
                  Text(
                    "special_specifications".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: brandDarkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5)),
                      ],
                      border: Border.all(color: Colors.black.withOpacity(0.04)),
                    ),
                    child: _buildSpecificDetails(order),
                  ),
                ],
                const SizedBox(height: 32),
                
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandDarkText,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 0,
                  ),
                  child: Text(
                    "close_window".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: brandMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isHighlight ? brandBlue : brandDarkText,
          ),
        ),
      ],
    );
  }

  Widget _buildSpecificDetails(Map<String, dynamic> order) {
    if (order['houseSize'] == null && order['pestServiceType'] == null) {
      return Text(
        "no_additional_details".tr,
        style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: brandMuted),
      );
    }
    if (order['serviceType'] == 'Furniture') {
      String sizeKey = order['houseSize'] == 'Small' ? 'small' : order['houseSize'] == 'Medium' ? 'medium' : 'large';
      return Column(
        children: [
          _buildDetailRow("house_size".tr, sizeKey.tr),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
          _buildDetailRow("floor".tr, "${order['floor'] ?? ''}"),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
          _buildDetailRow("elevator_available".tr, (order['hasElevator'] ?? false) ? "yes_available".tr : "no_elevator".tr),
        ],
      );
    } else if (order['serviceType'] == 'PestControl') {
      String pestTypeKey = "general_pest";
      if (order['pestServiceType'] == 'Insects') pestTypeKey = "insects";
      if (order['pestServiceType'] == 'Rodents') pestTypeKey = "rodents";

      return Column(
        children: [
          _buildDetailRow("pest_control_type".tr, pestTypeKey.tr),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: Color(0xFFF5F5F7))),
          _buildDetailRow("total_area".tr, "${order['area'] ?? ''} ${"sq_m".tr}"),
        ],
      );
    }
    return const SizedBox();
  }

  String _getServiceTitle(String type) {
    switch (type) {
      case 'Furniture': return "furniture_transport".tr;
      case 'Towing': return "car_towing".tr;
      case 'PestControl': return "pest_control".tr;
      default: return "general_service".tr;
    }
  }

  IconData _getServiceIcon(String type) {
    switch (type) {
      case 'Furniture': return Icons.king_bed_rounded;
      case 'Towing': return Icons.local_shipping_rounded;
      case 'PestControl': return Icons.bug_report_rounded;
      default: return Icons.build_circle_rounded;
    }
  }
}

class _AnimatedOrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final VoidCallback onTap;

  const _AnimatedOrderCard({required this.order, required this.onTap});

  @override
  State<_AnimatedOrderCard> createState() => _AnimatedOrderCardState();
}

class _AnimatedOrderCardState extends State<_AnimatedOrderCard> {
  bool _isPressed = false;
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);

  @override
  Widget build(BuildContext context) {
    String serviceType = widget.order['serviceType'] ?? 'General';
    String status = widget.order['status'] ?? 'Pending';
    double? price = widget.order['total'] != null ? double.tryParse(widget.order['total'].toString()) : null;
    
    IconData serviceIcon = Icons.build_circle_rounded;
    Color iconColor = brandOrange;
    if(serviceType == 'Furniture') { serviceIcon = Icons.king_bed_rounded; iconColor = brandOrange; }
    else if (serviceType == 'Towing') { serviceIcon = Icons.local_shipping_rounded; iconColor = brandBlue; }
    else if (serviceType == 'PestControl') { serviceIcon = Icons.bug_report_rounded; iconColor = const Color(0xFF34C759); }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isPressed ? 0.02 : 0.05),
                blurRadius: _isPressed ? 10 : 24,
                offset: _isPressed ? const Offset(0, 4) : const Offset(0, 12),
              ),
            ],
            border: Border.all(color: Colors.black.withOpacity(0.03)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: iconColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(serviceIcon, color: iconColor, size: 24),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getServiceTitle(serviceType),
                                      style: const TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF1D1D1F),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "${"order_number".tr}: #${widget.order['id']}",
                                      style: const TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF86868B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildStatusChip(status),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Divider(height: 1, color: Color(0xFFF5F5F7)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Price",
                              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: const Color(0xFF86868B), fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              price != null ? "$price ${"sar".tr}" : "to_be_determined".tr,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: price != null ? brandBlue : const Color(0xFF1D1D1F),
                              ),
                            ),
                          ],
                        ),
                        if (widget.order['distanceKm'] != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.route_rounded, size: 14, color: Color(0xFF86868B)),
                                const SizedBox(width: 4),
                                Text(
                                  "${widget.order['distanceKm']} ${"km".tr}",
                                  style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF86868B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getServiceTitle(String type) {
    switch (type) {
      case 'Furniture': return "furniture_transport".tr;
      case 'Towing': return "car_towing".tr;
      case 'PestControl': return "pest_control".tr;
      default: return "general_service".tr;
    }
  }
}

Widget _buildStatusChip(String status) {
  Color labelColor;
  Color bgColor;
  String statusKey;
  switch (status) {
    case 'Pending':
      statusKey = "pending";
      labelColor = Colors.orange.shade700;
      bgColor = Colors.orange.shade50;
      break;
    case 'Accepted':
      statusKey = "accepted";
      labelColor = const Color(0xFF0066CC);
      bgColor = const Color(0xFF0066CC).withOpacity(0.1);
      break;
    case 'InProgress':
      statusKey = "in_progress";
      labelColor = const Color(0xFF0066CC);
      bgColor = const Color(0xFF0066CC).withOpacity(0.1);
      break;
    case 'Completed':
      statusKey = "completed";
      labelColor = Colors.green.shade700;
      bgColor = Colors.green.shade50;
      break;
    case 'Cancelled':
      statusKey = "cancelled";
      labelColor = Colors.red.shade700;
      bgColor = Colors.red.shade50;
      break;
    default:
      statusKey = "unknown";
      labelColor = Colors.grey.shade700;
      bgColor = Colors.grey.shade100;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: labelColor.withOpacity(0.2)),
    ),
    child: Text(
      statusKey.tr,
      style: TextStyle(
        fontFamily: 'Cairo',
        color: labelColor,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
