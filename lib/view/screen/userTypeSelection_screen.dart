import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/view/screen/auth/login_screen.dart';
import 'package:nobilmove_customer/view/screen/gust/SelectServiceScreen.dart';


class UserTypeSelectionScreen extends StatefulWidget {
  const UserTypeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<UserTypeSelectionScreen> createState() => _UserTypeSelectionScreenState();
}

class _UserTypeSelectionScreenState extends State<UserTypeSelectionScreen> with TickerProviderStateMixin {
  int selectedType = 0; // 1 = Customer (Orange), 2 = Provider (Blue)

  late final AnimationController _fadeController;
  late final Animation<double> _fadeInAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeInAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    ));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _handleNavigation() {
    if (selectedType == 1) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const SelectServiceScreen(),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        ),
      );
    } else if (selectedType == 2) {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
        backgroundColor: const Color(0xFFFBFBFD),
        body: Stack(
          children: [
            // ======================== BACKGROUND BLOBS ========================
            Positioned(
              top: -screenWidth * 0.2,
              left: isRtl ? -screenWidth * 0.2 : null,
              right: isRtl ? null : -screenWidth * 0.2,
              child: Container(
                width: screenWidth * 0.8,
                height: screenWidth * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF9933).withOpacity(0.18),
                      const Color(0xFFFF9933).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: screenWidth * 0.1,
              left: isRtl ? null : -screenWidth * 0.3,
              right: isRtl ? -screenWidth * 0.3 : null,
              child: Container(
                width: screenWidth * 0.9,
                height: screenWidth * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF0066CC).withOpacity(0.15),
                      const Color(0xFF0066CC).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // ======================== MAIN CONTENT ========================
            SafeArea(
              child: FadeTransition(
                opacity: _fadeInAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 24),
                                  
                                  // ======================== HEADER ========================
                                  Center(
                                    child: ClipRRect(
                                      borderRadius: BorderRadiusGeometry.circular(20),
                                      child: Image.asset(
                                        'assets/images/logo.png',
                                        fit: BoxFit.cover,
                                        width: 200,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Text(
                                    "Welcome to Noble Move".tr,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF1D1D1F),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const Spacer(),
                                  const SizedBox(height: 20),

                                  // ======================== CARDS ========================
                                  _SelectionCard(
                                    index: 1,
                                    title: "I'm looking for a service".tr,
                                    description: "Browse thousands of services and easily order what you need.".tr,
                                    iconData: Icons.travel_explore_rounded,
                                    themeColor: const Color(0xFFFF9933),
                                    isSelected: selectedType == 1,
                                    onTap: () => setState(() => selectedType = 1),
                                  ),
                                  const SizedBox(height: 20),
                                  _SelectionCard(
                                    index: 2,
                                    title: "I am a service provider".tr,
                                    description: "Offer your services, receive orders, and increase your profits.".tr,
                                    iconData: Icons.workspace_premium_rounded,
                                    themeColor: const Color(0xFF0066CC),
                                    isSelected: selectedType == 2,
                                    onTap: () => setState(() => selectedType = 2),
                                  ),
                                  
                                  const Spacer(),
                                  const SizedBox(height: 40),

                                  // ======================== BUTTON ========================
                                  _ActionButton(
                                    selectedType: selectedType,
                                    onPressed: selectedType == 0 ? null : _handleNavigation,
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  // ======================== LOGIN LINK ========================
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Already have an account?".tr,
                                        style: const TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF86868B),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Get.to(() => const LoginScreen());
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          "Login".tr,
                                          style: const TextStyle(
                                            fontFamily: 'Cairo',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0066CC),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      );
  }
}

class _SelectionCard extends StatelessWidget {
  final int index;
  final String title;
  final String description;
  final IconData iconData;
  final Color themeColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectionCard({
    Key? key,
    required this.index,
    required this.title,
    required this.description,
    required this.iconData,
    required this.themeColor,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isSelected ? 1.02 : 1.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: isSelected ? themeColor.withOpacity(0.12) : Colors.black.withOpacity(0.03),
              blurRadius: isSelected ? 24 : 16,
              offset: isSelected ? const Offset(0, 8) : const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected ? themeColor : Colors.black.withOpacity(0.06),
                  width: isSelected ? 2.0 : 1.0,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(24),
                  splashColor: themeColor.withOpacity(0.05),
                  highlightColor: themeColor.withOpacity(0.02),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: isSelected ? themeColor.withOpacity(0.12) : themeColor.withOpacity(0.06),
                            shape: BoxShape.circle,
                          ),
                          child: AnimatedScale(
                            scale: isSelected ? 1.1 : 1.0,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              iconData,
                              color: themeColor,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1D1D1F),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                description,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF86868B),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedOpacity(
                              opacity: isSelected ? 1.0 : 0.0,
                              duration: const Duration(milliseconds: 250),
                              child: AnimatedScale(
                                scale: isSelected ? 1.0 : 0.7,
                                duration: const Duration(milliseconds: 250),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: themeColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: isSelected ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 250),
                              child: AnimatedScale(
                                scale: isSelected ? 0.7 : 1.0,
                                duration: const Duration(milliseconds: 250),
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Colors.black.withOpacity(0.25),
                                  size: 18,
                                ),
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
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final int selectedType;
  final VoidCallback? onPressed;

  const _ActionButton({
    Key? key,
    required this.selectedType,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = selectedType != 0;
    
    Color primaryColor = const Color(0xFFE5E5EA);
    Color secondaryColor = const Color(0xFFE5E5EA);
    
    if (selectedType == 1) {
      primaryColor = const Color(0xFFFF9933);
      secondaryColor = const Color(0xFFFFB366);
    } else if (selectedType == 2) {
      primaryColor = const Color(0xFF0066CC);
      secondaryColor = const Color(0xFF3399FF);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: isEnabled ? [primaryColor, secondaryColor] : [const Color(0xFFE5E5EA), const Color(0xFFE5E5EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: isEnabled ? primaryColor.withOpacity(0.35) : Colors.transparent,
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Text(
                  "tracking".tr,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white 
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: isEnabled ? Colors.white : const Color(0xFF9E9E9E),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}