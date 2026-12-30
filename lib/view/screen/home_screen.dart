import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/home_controller.dart'; 
import 'package:nobilmove_customer/core/theme/app_theme.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  String _currentAddress = 'to_be_determined'.tr;

  // Unified Theme Colors from AppColors
  static const Color brandOrange = AppColors.primaryOrange;
  static const Color brandBlue = AppColors.primaryNavy;
  static const Color brandDarkText = AppColors.textPrimary;
  static const Color brandMuted = AppColors.textSecondary;
  static const Color brandSurface = AppColors.background;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeController.forward();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return;
    } 

    try {
      Position position = await Geolocator.getCurrentPosition();
      List<Placemark> placemarks = await Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress = '${place.locality ?? place.subAdministrativeArea}, ${place.country}';
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    Widget buildHomeBody() {
      return SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row (Notification and Location)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Right side in RTL (Location)
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: brandOrange, size: 32),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current location'.tr,
                            style: const TextStyle(
                              color: brandMuted,
                              fontSize: 12,
                              fontFamily: 'Cairo',
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                _currentAddress,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  fontFamily: 'Cairo',
                                  color: brandDarkText,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down, color: brandMuted, size: 18),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Left side in RTL (Notification)
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(Icons.notifications_none_rounded, size: 32, color: brandDarkText),
                      Obx(() {
                        if (controller.notificationCount.value > 0) {
                          return Positioned(
                            right: 4,
                            top: 2,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: brandOrange,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Hero Section (Map and Logo)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Right side in RTL (Map)
                  Expanded(
                    flex: 1,
                    child: Image.asset(
                      'assets/images/map.png',
                      height: 140,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(height: 140, child: Placeholder()),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Left side in RTL (Logo and Texts)
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          width: 130,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(width: 130, height: 60, child: Placeholder()),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'welcome_to_nobilmove'.tr,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            color: brandDarkText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'how_can_we_help_you_today'.tr,
                          style: const TextStyle(
                            fontSize: 13,
                            color: brandMuted,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Grid of Services
              FadeTransition(
                opacity: _fadeController,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.05),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _fadeController,
                    curve: Curves.easeOutCubic,
                  )),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.78,
                    children: [
                      _AnimatedServiceCard(
                        title: 'Luxury Furniture Moving'.tr,
                        subtitle: 'Complete professional transportation services with the latest trucks.'.tr,
                        imagePath: 'assets/images/service_furniture.jpg',
                        buttonColor: brandOrange,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          controller.selectService(0);
                        },
                      ),
                      _AnimatedServiceCard(
                        title: 'Car rescue and towing'.tr,
                        subtitle: 'Immediate roadside assistance and safe towing of your vehicle.'.tr,
                        imagePath: 'assets/images/service_towing.jpg',
                        buttonColor: brandBlue,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          controller.selectService(1);
                        },
                      ),
                      _AnimatedServiceCard(
                        title: 'Pest control and disinfection'.tr,
                        subtitle: 'Protect your home with the latest safe and certified materials.'.tr,
                        imagePath: 'assets/images/service_pest_control.jpg',
                        buttonColor: brandOrange,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          controller.selectService(2);
                        },
                      ),
                      // _AnimatedServiceCard(
                      //   title: 'goods_transport'.tr,
                      //   subtitle: 'goods_transport_desc'.tr,
                      //   imagePath: 'assets/images/landing3.png',
                      //   buttonColor: brandBlue,
                      //   onTap: () {
                      //     HapticFeedback.lightImpact();
                      //     controller.selectService(3);
                      //   },
                      // ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Support Banner
              FadeTransition(
                opacity: _fadeController,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6ED),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      // Right side in RTL (Arrow)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: brandOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Middle (Text)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'need_help'.tr,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                fontFamily: 'Cairo',
                                color: brandDarkText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'support_team_ready'.tr,
                              style: const TextStyle(
                                color: brandMuted,
                                fontSize: 11,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Left side in RTL (Headset)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.headset_mic_rounded,
                          color: brandOrange,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 120), // Padding for the floating navbar
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true, 
      body: Obx(() => controller.getPages(buildHomeBody())[controller.currentIndex.value]),
      bottomNavigationBar: _buildFloatingNavbar(controller),
    );
  }

  Widget _buildFloatingNavbar(HomeController controller) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 30), 
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.black.withOpacity(0.05), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: brandBlue.withOpacity(0.08), 
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavbarItem(index: 0, icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: "my_account".tr, controller: controller),
              _buildNavbarItem(index: 1, icon: Icons.headset_mic_outlined, activeIcon: Icons.headset_mic_rounded, label: "support".tr, controller: controller),
              _buildNavbarItem(index: 2, icon: Icons.local_shipping_outlined, activeIcon: Icons.local_shipping_rounded, label: "my_Orders".tr, controller: controller, showBadge: true),
              _buildNavbarItem(index: 3, icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: "home".tr, controller: controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavbarItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required HomeController controller,
    bool showBadge = false,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        controller.changeTab(index);
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Obx(() {
        final bool isActive = controller.currentIndex.value == index;
        final Color activeColor = brandBlue; 
        final Color inactiveColor = brandMuted;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.only(bottom: 6),
                  width: isActive ? 12 : 0,
                  height: 3,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive ? activeColor : inactiveColor,
                  size: 24,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    color: isActive ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
            if (showBadge && controller.ordersCount.value > 0)
              Positioned(
                top: 2,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: brandOrange,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Center(
                    child: Text(
                      '${controller.ordersCount.value}',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _AnimatedServiceCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final Color buttonColor;
  final VoidCallback onTap;

  const _AnimatedServiceCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.buttonColor,
    required this.onTap,
  });

  @override
  State<_AnimatedServiceCard> createState() => _AnimatedServiceCardState();
}

class _AnimatedServiceCardState extends State<_AnimatedServiceCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                spreadRadius: 0,
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.asset(
                    widget.imagePath,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Placeholder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: 'Cairo',
                    color: Color(0xFF1D1D1F),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontFamily: 'Cairo',
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: widget.buttonColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}