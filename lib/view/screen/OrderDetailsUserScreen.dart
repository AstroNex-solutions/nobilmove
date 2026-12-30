import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import '../widget/MapPickerScreen.dart'; 
import '../screen/ConfirmOrderUserScreen.dart'; 

class OrderDetailsUserScreen extends StatefulWidget {
  final Map<String, dynamic> selectedService;
  const OrderDetailsUserScreen({Key? key, required this.selectedService}) : super(key: key);
  @override
  State<OrderDetailsUserScreen> createState() => _OrderDetailsUserScreenState();
} 

class _OrderDetailsUserScreenState extends State<OrderDetailsUserScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Geolocation fields (Compatible with Backend numeric models)
  LatLng? _pickupLocation;
  LatLng? _dropoffLocation;

  // Furniture moving fields
  String? _homeSize;
  int _floorLevel = 0;
  bool _hasElevator = false;

  // Pest control fields
  double _sprayArea = 50.0;
  String? _pestType;

  @override
  void initState() {
    super.initState();
    // Initialize localized defaults
    _homeSize = 'Small apartment'.tr;
    _pestType = 'Cockroaches and ants'.tr;
  }

  // إصلاح جذري: التحقق الحقيقي بناءً على الـ type الموحد القادم من الـ Controller والـ Backend
  bool _isService(String serviceType) {
    final currentType = widget.selectedService['type'].toString();
    return currentType.toLowerCase() == serviceType.toLowerCase();
  }

  // Helper method to open map and fetch coordinates
  Future<void> _pickLocation(bool isPickup, Color themeColor) async {
    final LatLng? result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(
          title: isPickup ? "Specify pickup location".tr : "Specify delivery destination".tr,
          themeColor: themeColor,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (isPickup) {
          _pickupLocation = result;
        } else {
          _dropoffLocation = result;
        }
      });
    }
  }

  void _proceedToConfirmation() {
    // Validate required geographical fields for each service
    if (_isService("Furniture") || _isService("Towing")) {
      if (_pickupLocation == null || _dropoffLocation == null) {
        AppDialogs.showWarning(message: "Please specify the start and end locations on the map.".tr);
        return;
      }
    }
    if (_isService("PestControl") && _pickupLocation == null) {
      AppDialogs.showWarning(message: "Please locate the spraying site on the map.".tr);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    // Prepare Payload to strictly match Backend Sequelize Model
    Map<String, dynamic> collectedDetails = {};

    if (_isService("Furniture")) {
      String sizeBackend = 'Small';
      if (_homeSize == 'Medium apartment'.tr) sizeBackend = 'Medium';
      if (_homeSize == 'Large apartment'.tr || _homeSize == 'Villa / Duplex'.tr) sizeBackend = 'Large';

      collectedDetails = {
        "serviceType": "Furniture",
        "pickupLat": _pickupLocation!.latitude,
        "pickupLng": _pickupLocation!.longitude,
        "dropoffLat": _dropoffLocation!.latitude,
        "dropoffLng": _dropoffLocation!.longitude,
        "houseSize": sizeBackend,
        "floor": _floorLevel,
        "hasElevator": _hasElevator,
      };
    } else if (_isService("Towing")) {
      collectedDetails = {
        "serviceType": "Towing",
        "pickupLat": _pickupLocation!.latitude,
        "pickupLng": _pickupLocation!.longitude,
        "dropoffLat": _dropoffLocation!.latitude,
        "dropoffLng": _dropoffLocation!.longitude,
      };
    } else if (_isService("PestControl")) {
      String pestTypeBackend = 'Insects';
      if (_pestType == 'Rodents and mice'.tr) pestTypeBackend = 'Rodents';
      if (_pestType == 'Termites'.tr) pestTypeBackend = 'Mice';
      if (_pestType == 'Comprehensive sanitization and disinfection'.tr) pestTypeBackend = 'ComprehensiveControl';

      collectedDetails = {
        "serviceType": "PestControl",
        "pickupLat": _pickupLocation!.latitude,
        "pickupLng": _pickupLocation!.longitude,
        "pestServiceType": pestTypeBackend,
        "area": _sprayArea,
      };
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => ConfirmOrderUserScreen(
          serviceData: widget.selectedService,
          customDetails: collectedDetails,
        ),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color themeColor = widget.selectedService['color'] ?? const Color(0xFFFF9933);
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFD),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFBFBFD).withOpacity(0.8),
        elevation: 0,
        scrolledUnderElevation: 1,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1D1D1F), size: 16),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          widget.selectedService['title'] ?? "Service Details".tr,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F)),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // ======================== LUXURY BACKGROUND GLOW ========================
          Positioned(
            top: -screenWidth * 0.2,
            right: -screenWidth * 0.3,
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
          
          Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Please specify service details and location".tr,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1D1D1F)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "We rely on Google Maps to accurately determine distances to ensure fair pricing and kilometer calculations.".tr,
                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Color(0xFF86868B), height: 1.4),
                        ),
                        const SizedBox(height: 28),

                        // ======================== Furniture Moving Details ========================
                        if (_isService("Furniture")) ...[
                          _buildSectionTitle("Moving and Loading Locations".tr),
                          _buildMapLocationSelector(
                            label: "Current Pickup Location (From)".tr,
                            isSet: _pickupLocation != null,
                            onTap: () => _pickLocation(true, themeColor),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 14),
                          _buildMapLocationSelector(
                            label: "Drop-off Destination (To)".tr,
                            isSet: _dropoffLocation != null,
                            onTap: () => _pickLocation(false, themeColor),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 28),
                          _buildSectionTitle("Current Home Details".tr),
                          _buildDropdownField(
                            label: "Home Size".tr,
                            value: _homeSize,
                            items: ['Small apartment'.tr, 'Medium apartment'.tr, 'Large apartment'.tr, 'Villa / Duplex'.tr],
                            onChanged: (val) => setState(() => _homeSize = val),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.black.withOpacity(0.04)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text("Current Floor".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F))),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          _buildCounterButton(Icons.remove, () {
                                            if (_floorLevel > 0) setState(() => _floorLevel--);
                                          }),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 18.0),
                                            child: Text("$_floorLevel", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1D1D1F))),
                                          ),
                                          _buildCounterButton(Icons.add, () => setState(() => _floorLevel++)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(width: 1, height: 50, color: Colors.black.withOpacity(0.06)),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 12.0, left: 12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text("Elevator".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F))),
                                        SwitchListTile.adaptive(
                                          contentPadding: EdgeInsets.zero,
                                          title: Text("Available?".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Color(0xFF86868B))),
                                          value: _hasElevator,
                                          activeColor: themeColor,
                                          onChanged: (val) => setState(() => _hasElevator = val),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // ======================== Towing Details ========================
                        if (_isService("Towing")) ...[
                          _buildSectionTitle("Rescue and Towing Location via Map".tr),
                          _buildMapLocationSelector(
                            label: "Breakdown Point (Pickup Location)".tr,
                            isSet: _pickupLocation != null,
                            onTap: () => _pickLocation(true, themeColor),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 14),
                          _buildMapLocationSelector(
                            label: "Delivery Destination (Workshop / Service Center)".tr,
                            isSet: _dropoffLocation != null,
                            onTap: () => _pickLocation(false, themeColor),
                            themeColor: themeColor,
                          ),
                        ],

                        // ======================== Pest Control Details ========================
                        if (_isService("PestControl")) ...[
                          _buildSectionTitle("Spraying Site and Area".tr),
                          _buildMapLocationSelector(
                            label: "Locate the property on the map".tr,
                            isSet: _pickupLocation != null,
                            onTap: () => _pickLocation(true, themeColor),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 24),
                          _buildDropdownField(
                            label: "Pest Control Service Type".tr,
                            value: _pestType,
                            items: ['Cockroaches and ants'.tr, 'Rodents and mice'.tr, 'Termites'.tr, 'Comprehensive sanitization and disinfection'.tr],
                            onChanged: (val) => setState(() => _pestType = val),
                            themeColor: themeColor,
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.black.withOpacity(0.04)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Area to be sprayed".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F))),
                                    Text("${_sprayArea.toInt()} ${"square meters".tr}", style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold, color: themeColor)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    activeTrackColor: themeColor,
                                    inactiveTrackColor: themeColor.withOpacity(0.12),
                                    thumbColor: themeColor,
                                    overlayColor: themeColor.withOpacity(0.2),
                                  ),
                                  child: Slider.adaptive(
                                    value: _sprayArea,
                                    min: 20,
                                    max: 500,
                                    divisions: 48,
                                    label: "${_sprayArea.toInt()} m²",
                                    onChanged: (val) => setState(() => _sprayArea = val),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ======================== BOTTOM ACTION BUTTON ========================
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 34),
                  child: Container(
                    height: 60,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: LinearGradient(
                        colors: [themeColor, themeColor.withOpacity(0.85)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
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
                        onTap: _proceedToConfirmation,
                        borderRadius: BorderRadius.circular(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Next (Calculate Cost)".tr,
                              style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 4.0),
      child: Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F))),
    );
  }

  Widget _buildMapLocationSelector({
    required String label, 
    required bool isSet, 
    required VoidCallback onTap, 
    required Color themeColor
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSet ? Colors.green.withOpacity(0.5) : Colors.black.withOpacity(0.05), width: isSet ? 1.5 : 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSet ? Colors.green.withOpacity(0.1) : themeColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(isSet ? Icons.check_circle_rounded : Icons.map_rounded, color: isSet ? Colors.green : themeColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isSet ? "Location successfully specified on map".tr : label,
                    style: TextStyle(
                      fontFamily: 'Cairo', 
                      fontSize: 14, 
                      fontWeight: isSet ? FontWeight.w700 : FontWeight.w500,
                      color: isSet ? const Color(0xFF1D1D1F) : const Color(0xFF86868B)
                    ),
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF86868B)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label, 
    required String? value, 
    required List<String> items, 
    required Function(String?) onChanged,
    required Color themeColor,
  }) {
    final String? safeValue = items.contains(value) ? value : (items.isNotEmpty ? items.first : null);

    return DropdownButtonFormField<String>(
      value: safeValue,
      dropdownColor: Colors.white,
      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF86868B)),
      items: items.map((e) => DropdownMenuItem(
        value: e, 
        child: Text(e, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Color(0xFF1D1D1F))),
      )).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, color: Color(0xFF86868B)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), 
          borderSide: BorderSide(color: Colors.black.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), 
          borderSide: BorderSide(color: themeColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCounterButton(IconData icon, VoidCallback onPressed) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F7), 
        shape: BoxShape.circle, 
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: IconButton(
        icon: Icon(icon, size: 16), 
        onPressed: onPressed, 
        color: const Color(0xFF1D1D1F),
        padding: EdgeInsets.zero,
      ),
    );
  }
}