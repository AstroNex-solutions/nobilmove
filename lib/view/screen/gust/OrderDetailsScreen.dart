import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/view/screen/gust/ConfirmOrderScreen.dart';
import '../../widget/MapPickerScreen.dart'; 

class OrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> selectedService;
  const OrderDetailsScreen({Key? key, required this.selectedService}) : super(key: key);

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  // Geolocation fields
  LatLng? _pickupLocation;
  LatLng? _dropoffLocation;

  // Furniture moving fields
  String? _homeSize;
  int _floorLevel = 0;
  bool _hasElevator = false;

  // Pest control fields
  double _sprayArea = 50.0;
  String? _pestType;

  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _homeSize = 'Small apartment'.tr;
    _pestType = 'Cockroaches and ants'.tr;

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  bool _isService(String text) {
    final serviceKey = widget.selectedService['key'].toString();
    if (text == "نقل") return serviceKey == "moving";
    if (text == "سحب") return serviceKey == "towing";
    if (text == "مكافحة") return serviceKey == "pest";
    return false;
  }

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
    HapticFeedback.lightImpact();
    // Validate required geographical fields for each service
    if (_isService("نقل") || _isService("سحب")) {
      if (_pickupLocation == null || _dropoffLocation == null) {
        _showErrorSnackBar("Please specify the start and end locations on the map.".tr);
        return;
      }
    }
    if (_isService("مكافحة") && _pickupLocation == null) {
      _showErrorSnackBar("Please locate the spraying site on the map.".tr);
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    Map<String, dynamic> collectedDetails = {};

    if (_isService("نقل")) {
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
    } else if (_isService("سحب")) {
      collectedDetails = {
        "serviceType": "Towing",
        "pickupLat": _pickupLocation!.latitude,
        "pickupLng": _pickupLocation!.longitude,
        "dropoffLat": _dropoffLocation!.latitude,
        "dropoffLng": _dropoffLocation!.longitude,
      };
    } else if (_isService("مكافحة")) {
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
        pageBuilder: (_, __, ___) => ConfirmOrderScreen(
          serviceData: widget.selectedService,
          customDetails: collectedDetails,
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

  void _showErrorSnackBar(String message) {
    AppDialogs.showWarning(message: message);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final Color themeColor = widget.selectedService['color'] ?? const Color(0xFFFF9933);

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
                  colors: [
                    themeColor.withOpacity(0.12),
                    themeColor.withOpacity(0.0),
                  ],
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
                  colors: [
                    themeColor.withOpacity(0.08),
                    themeColor.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          // ======================== MAIN CONTENT ========================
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
                        onPressed: () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.selectedService['name'],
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
                  child: Form(
                    key: _formKey,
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
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 100), // padding for bottom button
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Please specify service details and location".tr,
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1D1D1F)),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "We rely on Google Maps to accurately determine distances to ensure fair pricing and kilometer calculations.".tr,
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: Color(0xFF86868B), height: 1.5, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 32),

                              // ======================== Furniture Moving Details ========================
                              if (_isService("نقل")) ...[
                                _buildSectionTitle("Moving and Loading Locations".tr, Icons.map_rounded, themeColor),
                                _buildMapLocationSelector(
                                  label: "Current Pickup Location (From)".tr,
                                  isSet: _pickupLocation != null,
                                  onTap: () => _pickLocation(true, themeColor),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 16),
                                _buildMapLocationSelector(
                                  label: "Drop-off Destination (To)".tr,
                                  isSet: _dropoffLocation != null,
                                  onTap: () => _pickLocation(false, themeColor),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 32),
                                _buildSectionTitle("Current Home Details".tr, Icons.home_rounded, themeColor),
                                _buildDropdownField(
                                  label: "Home Size".tr,
                                  value: _homeSize,
                                  items: ['Small apartment'.tr, 'Medium apartment'.tr, 'Large apartment'.tr, 'Villa / Duplex'.tr],
                                  onChanged: (val) => setState(() => _homeSize = val),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 20),
                                _buildFloorAndElevator(themeColor),
                              ],

                              // ======================== Towing Details ========================
                              if (_isService("سحب")) ...[
                                _buildSectionTitle("Rescue and Towing Location via Map".tr, Icons.map_rounded, themeColor),
                                _buildMapLocationSelector(
                                  label: "Breakdown Point (Pickup Location)".tr,
                                  isSet: _pickupLocation != null,
                                  onTap: () => _pickLocation(true, themeColor),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 16),
                                _buildMapLocationSelector(
                                  label: "Delivery Destination (Workshop / Service Center)".tr,
                                  isSet: _dropoffLocation != null,
                                  onTap: () => _pickLocation(false, themeColor),
                                  themeColor: themeColor,
                                ),
                              ],

                              // ======================== Pest Control Details ========================
                              if (_isService("مكافحة")) ...[
                                _buildSectionTitle("Spraying Site and Area".tr, Icons.map_rounded, themeColor),
                                _buildMapLocationSelector(
                                  label: "Locate the property on the map".tr,
                                  isSet: _pickupLocation != null,
                                  onTap: () => _pickLocation(true, themeColor),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 32),
                                _buildSectionTitle("Service Options".tr, Icons.settings_rounded, themeColor),
                                _buildDropdownField(
                                  label: "Pest Control Service Type".tr,
                                  value: _pestType,
                                  items: ['Cockroaches and ants'.tr, 'Rodents and mice'.tr, 'Termites'.tr, 'Comprehensive sanitization and disinfection'.tr],
                                  onChanged: (val) => setState(() => _pestType = val),
                                  themeColor: themeColor,
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Area to be sprayed".tr,
                                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1D1D1F)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: themeColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "${_sprayArea.toInt()} ${"square meters".tr}",
                                        style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: themeColor),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 6,
                                    activeTrackColor: themeColor,
                                    inactiveTrackColor: themeColor.withOpacity(0.2),
                                    thumbColor: Colors.white,
                                    overlayColor: themeColor.withOpacity(0.1),
                                    valueIndicatorColor: themeColor,
                                  ),
                                  child: Slider(
                                    value: _sprayArea,
                                    min: 20,
                                    max: 500,
                                    divisions: 48,
                                    label: "${_sprayArea.toInt()} m²",
                                    onChanged: (val) => setState(() => _sprayArea = val),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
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
              child: _AnimatedNextButton(
                themeColor: themeColor,
                onPressed: _proceedToConfirmation,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, Color themeColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: themeColor),
          const SizedBox(width: 8),
          Text(
            title, 
            style: const TextStyle(
              fontFamily: 'Cairo', 
              fontSize: 18, 
              fontWeight: FontWeight.w700, 
              color: Color(0xFF1D1D1F),
            )
          ),
        ],
      ),
    );
  }

  Widget _buildMapLocationSelector({
    required String label, 
    required bool isSet, 
    required VoidCallback onTap, 
    required Color themeColor
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSet ? themeColor.withOpacity(0.4) : Colors.black.withOpacity(0.05), 
          width: isSet ? 1.5 : 1
        ),
        boxShadow: [
          BoxShadow(
            color: isSet ? themeColor.withOpacity(0.08) : Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSet ? const Color(0xFF34C759).withOpacity(0.1) : themeColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSet ? Icons.check_circle_rounded : Icons.map_rounded, 
                    color: isSet ? const Color(0xFF34C759) : themeColor, 
                    size: 20
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    isSet ? "Location successfully specified on map".tr : label,
                    style: TextStyle(
                      fontFamily: 'Cairo', 
                      fontSize: 14, 
                      fontWeight: isSet ? FontWeight.w700 : FontWeight.w600,
                      color: isSet ? const Color(0xFF1D1D1F) : const Color(0xFF86868B)
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: isSet ? const Color(0xFF1D1D1F) : const Color(0xFF86868B)),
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: safeValue,
        dropdownColor: Colors.white,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF86868B)),
        items: items.map((e) => DropdownMenuItem(
          value: e, 
          child: Text(
            e, 
            style: const TextStyle(
              fontFamily: 'Cairo', 
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1D1D1F),
            ),
          ),
        )).toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF86868B)),
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), 
            borderSide: BorderSide(color: Colors.black.withOpacity(0.05)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16), 
            borderSide: BorderSide(color: themeColor, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildFloorAndElevator(Color themeColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Current Floor".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF86868B))),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildCounterButton(Icons.remove, () {
                      HapticFeedback.lightImpact();
                      if (_floorLevel > 0) setState(() => _floorLevel--);
                    }, themeColor),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "$_floorLevel", 
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1D1D1F))
                      ),
                    ),
                    _buildCounterButton(Icons.add, () {
                      HapticFeedback.lightImpact();
                      setState(() => _floorLevel++);
                    }, themeColor),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 50, width: 1, color: Colors.black.withOpacity(0.05)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Elevator".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF86868B))),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Available?".tr, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1D1D1F))),
                    Switch.adaptive(
                      value: _hasElevator,
                      activeColor: Colors.white,
                      activeTrackColor: themeColor,
                      onChanged: (val) {
                        HapticFeedback.selectionClick();
                        setState(() => _hasElevator = val);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton(IconData icon, VoidCallback onPressed, Color themeColor) {
    return Material(
      color: themeColor.withOpacity(0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, size: 20, color: themeColor),
        ),
      ),
    );
  }
}

class _AnimatedNextButton extends StatefulWidget {
  final Color themeColor;
  final VoidCallback onPressed;

  const _AnimatedNextButton({
    Key? key,
    required this.themeColor,
    required this.onPressed,
  }) : super(key: key);

  @override
  State<_AnimatedNextButton> createState() => _AnimatedNextButtonState();
}

class _AnimatedNextButtonState extends State<_AnimatedNextButton> {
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
                  "Next (Calculate Cost)".tr,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}