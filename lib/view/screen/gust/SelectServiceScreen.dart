import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:nobilmove_customer/core/theme/app_theme.dart';
import 'package:nobilmove_customer/view/screen/gust/OrderDetailsScreen.dart';

class SelectServiceScreen extends StatefulWidget {
  const SelectServiceScreen({Key? key}) : super(key: key);

  @override
  State<SelectServiceScreen> createState() => _SelectServiceScreenState();
}

class _SelectServiceScreenState extends State<SelectServiceScreen> {
  String _currentAddress = 'to_be_determined'.tr;

  @override
  void initState() {
    super.initState();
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                      const Icon(Icons.location_on, color: Color(0xFFFF7A00), size: 32),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current location'.tr,
                            style: const TextStyle(
                              color: Colors.grey,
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
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 18),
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
                      const Icon(Icons.notifications_none_rounded, size: 32),
                      Positioned(
                        right: 4,
                        top: 2,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7A00),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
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
                            color: Color(0xFF1D1D1F),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'how_can_we_help_you_today'.tr,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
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
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.78,
                children: [
                  _buildServiceCard(
                    context,
                    title: 'Luxury Furniture Moving'.tr,
                    subtitle: 'Complete professional transportation services with the latest trucks.'.tr,
                    imagePath: 'assets/images/service_furniture.jpg',
                    buttonColor: AppColors.primaryOrange,
                    serviceData: {
                      "id": 1,
                      "key": "moving",
                      "name": "Luxury Furniture Moving".tr,
                    },
                  ),
                  _buildServiceCard(
                    context,
                    title: 'Car rescue and towing'.tr,
                    subtitle: 'Immediate roadside assistance and safe towing of your vehicle.'.tr,
                    imagePath: 'assets/images/service_towing.jpg',
                    buttonColor: AppColors.primaryNavy,
                    serviceData: {
                      "id": 2,
                      "key": "towing",
                      "name": "Car rescue and towing".tr,
                    },
                  ),
                  _buildServiceCard(
                    context,
                    title: 'Pest control and disinfection'.tr,
                    subtitle: 'Protect your home with the latest safe and certified materials.'.tr,
                    imagePath: 'assets/images/service_pest_control.jpg',
                    buttonColor: AppColors.primaryOrange,
                    serviceData: {
                      "id": 3,
                      "key": "pest",
                      "name": "Pest control and disinfection".tr,
                    },
                  ),
                  // _buildServiceCard(
                  //   context,
                  //   title: 'goods_transport'.tr,
                  //   subtitle: 'goods_transport_desc'.tr,
                  //   imagePath: 'assets/images/landing3.png',
                  //   buttonColor: const Color(0xFF003366),
                  //   serviceData: {
                  //     "id": 4,
                  //     "key": "cargo",
                  //     "name": "goods_transport".tr,
                  //   },
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String imagePath,
    required Color buttonColor,
    required Map<String, dynamic> serviceData,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailsScreen(
              selectedService: serviceData,
            ),
          ),
        );
      },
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
                  imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Placeholder(),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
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
                subtitle,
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
                  color: buttonColor,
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
    );
  }
}