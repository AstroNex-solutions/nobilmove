import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';

class ProviderOrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const ProviderOrderDetailsScreen({super.key, required this.order});

  @override
  State<ProviderOrderDetailsScreen> createState() => _ProviderOrderDetailsScreenState();
}

class _ProviderOrderDetailsScreenState extends State<ProviderOrderDetailsScreen> {
  late Map<String, dynamic> currentOrder;
  final ProviderOrdersController controller = Get.find<ProviderOrdersController>();
  GoogleMapController? _mapController;
  bool _isMapExpanded = false;

  // Unified Light Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandOrangeDark = Color(0xFFFF7A00);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    currentOrder = Map<String, dynamic>.from(widget.order);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF34C759);
      case 'inprogress':
        return brandOrange;
      case 'accepted':
        return brandBlue;
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.amber.shade800;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'completed'.tr;
      case 'inprogress':
        return 'in_progress'.tr;
      case 'accepted':
        return 'accepted'.tr;
      case 'cancelled':
        return 'cancelled'.tr;
      case 'pending':
      default:
        return 'pending'.tr;
    }
  }

  String _getServiceTitle(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'furniture':
        return 'Luxury Furniture Moving'.tr;
      case 'towing':
        return 'Car rescue and towing'.tr;
      case 'pestcontrol':
        return 'Pest control and disinfection'.tr;
      default:
        return serviceType;
    }
  }

  IconData _getServiceIcon(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'furniture':
        return Icons.chair_rounded;
      case 'towing':
        return Icons.car_repair_rounded;
      case 'pestcontrol':
        return Icons.pest_control_rounded;
      default:
        return Icons.miscellaneous_services_rounded;
    }
  }

  LatLng? _getPickupLatLng() {
    if (currentOrder['pickupLat'] != null && currentOrder['pickupLng'] != null) {
      try {
        final lat = double.parse(currentOrder['pickupLat'].toString());
        final lng = double.parse(currentOrder['pickupLng'].toString());
        return LatLng(lat, lng);
      } catch (_) {}
    }
    return null;
  }

  LatLng? _getDropoffLatLng() {
    if (currentOrder['dropoffLat'] != null && currentOrder['dropoffLng'] != null) {
      try {
        final lat = double.parse(currentOrder['dropoffLat'].toString());
        final lng = double.parse(currentOrder['dropoffLng'].toString());
        return LatLng(lat, lng);
      } catch (_) {}
    }
    return null;
  }

  void _fitCameraToBounds(LatLng pickup, LatLng? dropoff) {
    if (_mapController == null) return;
    if (dropoff != null) {
      final bounds = LatLngBounds(
        southwest: LatLng(
          pickup.latitude < dropoff.latitude ? pickup.latitude : dropoff.latitude,
          pickup.longitude < dropoff.longitude ? pickup.longitude : dropoff.longitude,
        ),
        northeast: LatLng(
          pickup.latitude > dropoff.latitude ? pickup.latitude : dropoff.latitude,
          pickup.longitude > dropoff.longitude ? pickup.longitude : dropoff.longitude,
        ),
      );
      _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
    } else {
      _mapController!.animateCamera(CameraUpdate.newLatLngZoom(pickup, 15));
    }
  }

  Future<void> _handleStatusAction(String action) async {
    HapticFeedback.mediumImpact();
    final orderId = int.parse(currentOrder['id'].toString());
    final success = await controller.updateStatus(orderId, action);
    if (success) {
      setState(() {
        if (action == 'accept') currentOrder['status'] = 'Accepted';
        if (action == 'reject') currentOrder['status'] = 'Cancelled';
        if (action == 'start') currentOrder['status'] = 'InProgress';
        if (action == 'complete') currentOrder['status'] = 'Completed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final String status = (currentOrder['status'] ?? 'Pending').toString();
    final Color statusColor = _getStatusColor(status);
    final String serviceType = currentOrder['serviceType']?.toString() ?? '';
    final String serviceTitle = _getServiceTitle(serviceType);
    final LatLng? pickupLatLng = _getPickupLatLng();
    final LatLng? dropoffLatLng = _getDropoffLatLng();

    final customer = currentOrder['customer'];
    final String customerName = customer?['name']?.toString() ?? 'nobilmove_customer'.tr;
    final String customerPhone = customer?['phoneNumber']?.toString() ?? '';

    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withOpacity(0.04),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
            color: brandDarkText,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "${"order_number".tr} #${currentOrder['id']}",
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withOpacity(0.25)),
            ),
            child: Center(
              child: Text(
                _getStatusText(status),
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======================== MAP TRACKING CARD ========================
            _buildMapTrackingCard(pickupLatLng, dropoffLatLng, serviceType),

            const SizedBox(height: 20),

            // ======================== CUSTOMER INFO CARD ========================
            _buildCustomerCard(customerName, customerPhone),

            const SizedBox(height: 20),

            // ======================== SERVICE & COST CARD ========================
            _buildServiceCostCard(serviceTitle, serviceType),

            const SizedBox(height: 20),

            // ======================== SPECIAL SPECIFICATIONS ========================
            if (serviceType == 'Furniture' || serviceType == 'PestControl') ...[
              _buildSpecificationsCard(serviceType),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
      bottomSheet: _buildBottomActionBar(status),
    );
  }

  // ======================== MAP TRACKING WIDGET ========================
  Widget _buildMapTrackingCard(LatLng? pickup, LatLng? dropoff, String serviceType) {
    final bool hasCoordinates = pickup != null;
    final defaultLocation = const LatLng(24.7136, 46.6753); // Riyadh default
    final centerLocation = pickup ?? defaultLocation;

    final Set<Marker> markers = {};
    if (pickup != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup_marker'),
          position: pickup,
          infoWindow: InfoWindow(
            title: "service_location".tr,
            snippet: "pickup_point".tr,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        ),
      );
    }
    if (dropoff != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('dropoff_marker'),
          position: dropoff,
          infoWindow: InfoWindow(
            title: "delivery_destination".tr,
            snippet: "destination_point".tr,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    final Set<Polyline> polylines = {};
    if (pickup != null && dropoff != null) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('order_route'),
          points: [pickup, dropoff],
          color: brandBlue,
          width: 5,
          geodesic: true,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5E5EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header with Status & Route Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: brandBlue.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.near_me_rounded, color: brandBlue, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  "track_order_route".tr,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: brandDarkText,
                  ),
                ),
                const Spacer(),
                if (currentOrder['distanceKm'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F3F7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.route_rounded, size: 14, color: brandMuted),
                        const SizedBox(width: 4),
                        Text(
                          "${currentOrder['distanceKm']} ${"km".tr}",
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: brandDarkText,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Google Map Interactive Frame
          SizedBox(
            height: _isMapExpanded ? 380 : 220,
            width: double.infinity,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: centerLocation,
                    zoom: hasCoordinates ? 14.0 : 12.0,
                  ),
                  markers: markers,
                  polylines: polylines,
                  zoomControlsEnabled: false,
                  myLocationButtonEnabled: false,
                  mapToolbarEnabled: false,
                  gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                    Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
                  },
                  onMapCreated: (mapController) {
                    _mapController = mapController;
                    if (pickup != null) {
                      Future.delayed(const Duration(milliseconds: 300), () {
                        _fitCameraToBounds(pickup, dropoff);
                      });
                    }
                  },
                ),

                // Floating Controls
                Positioned(
                  top: 12,
                  right: 12,
                  child: Column(
                    children: [
                      // Expand / Minimize Height
                      _buildMapIconButton(
                        icon: _isMapExpanded ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          setState(() => _isMapExpanded = !_isMapExpanded);
                          if (pickup != null) {
                            Future.delayed(const Duration(milliseconds: 250), () {
                              _fitCameraToBounds(pickup, dropoff);
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                      // Recenter Camera
                      if (pickup != null)
                        _buildMapIconButton(
                          icon: Icons.my_location_rounded,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _fitCameraToBounds(pickup, dropoff);
                          },
                        ),
                    ],
                  ),
                ),

                // Bottom Legend Overlay
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildLegendItem(Colors.orange, "pickup_location_from".tr),
                        if (dropoff != null) ...[
                          Container(width: 1, height: 16, color: const Color(0xFFE5E5EA)),
                          _buildLegendItem(Colors.red, "delivery_location_to".tr),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapIconButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: brandDarkText, size: 20),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: brandDarkText,
          ),
        ),
      ],
    );
  }

  // ======================== CUSTOMER CARD ========================
  Widget _buildCustomerCard(String name, String phone) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E5EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: brandOrange.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded, color: brandOrange, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: brandDarkText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  phone.isNotEmpty ? phone : "registered_phone".tr,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: brandMuted,
                  ),
                ),
              ],
            ),
          ),
          if (phone.isNotEmpty)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                Clipboard.setData(ClipboardData(text: phone));
                AppDialogs.showSuccess(
                  title: "copied_to_clipboard".tr,
                  message: "phone_copied".tr,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: brandBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.phone_in_talk_rounded, size: 16, color: brandBlue),
                    const SizedBox(width: 6),
                    Text(
                      "call".tr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: brandBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ======================== SERVICE & COST CARD ========================
  Widget _buildServiceCostCard(String serviceTitle, String serviceType) {
    final price = (currentOrder['total'] ?? currentOrder['price'] ?? '0').toString();
    final delivery = (currentOrder['delivery'] ?? '0').toString();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E5EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: brandOrange.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_getServiceIcon(serviceType), color: brandOrange, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  serviceTitle,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: brandDarkText,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: Color(0xFFF2F2F7)),
          ),
          _buildPriceRow("Total Expected Cost".tr, "$price ${"sar".tr}", isTotal: true),
          const SizedBox(height: 8),
          _buildPriceRow("Delivery and transportation fees".tr, "$delivery ${"sar".tr}"),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String title, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: isTotal ? 14 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal ? brandDarkText : brandMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: isTotal ? 17 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isTotal ? brandOrangeDark : brandDarkText,
          ),
        ),
      ],
    );
  }

  // ======================== SERVICE SPECIFICATIONS CARD ========================
  Widget _buildSpecificationsCard(String serviceType) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E5EA)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 18, color: brandBlue),
              const SizedBox(width: 8),
              Text(
                "Service Details".tr,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: brandDarkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (serviceType == 'Furniture') ...[
            _buildSpecItem("house_size".tr, (currentOrder['houseSize']?.toString() ?? 'medium').tr),
            const SizedBox(height: 10),
            _buildSpecItem("floor".tr, "${currentOrder['floor'] ?? 1}"),
            const SizedBox(height: 10),
            _buildSpecItem(
              "elevator_available".tr,
              (currentOrder['hasElevator'] == true || currentOrder['hasElevator'] == 1)
                  ? "yes_available".tr
                  : "no_elevator".tr,
            ),
          ] else if (serviceType == 'PestControl') ...[
            _buildSpecItem("pest_control_type".tr, (currentOrder['pestServiceType']?.toString() ?? 'general_pest').tr),
            const SizedBox(height: 10),
            _buildSpecItem("total_area".tr, "${currentOrder['area'] ?? 100} ${"sq_m".tr}"),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecItem(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: brandMuted,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: brandDarkText,
            ),
          ),
        ],
      ),
    );
  }

  // ======================== BOTTOM ACTION BAR ========================
  Widget _buildBottomActionBar(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (status == 'Pending') ...[
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => _handleStatusAction('accept'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandBlue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    "accept_order".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _handleStatusAction('reject'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    "reject_order".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.red,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ] else if (status == 'Accepted') ...[
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleStatusAction('start'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandOrange,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    "start_order".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ] else if (status == 'InProgress') ...[
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleStatusAction('complete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF34C759),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    "complete_order".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ] else ...[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F3F7),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    status == 'Completed' ? "order_completed_successfully".tr : "order_closed".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: brandMuted,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
