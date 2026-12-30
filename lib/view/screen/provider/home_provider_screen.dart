import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/home_provider_controller.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/view/screen/provider/provider_order_details_screen.dart';
import 'package:nobilmove_customer/view/screen/provider/provider_notifications_screen.dart';

class HomeProviderScreen extends StatefulWidget {
  const HomeProviderScreen({super.key});

  @override
  State<HomeProviderScreen> createState() => _HomeProviderScreenState();
}

class _HomeProviderScreenState extends State<HomeProviderScreen> with SingleTickerProviderStateMixin {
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
    final HomeProviderController controller = Get.put(HomeProviderController());
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    Widget buildDashboard() {
      return Stack(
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
            bottom: -screenWidth * 0.1,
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

          SafeArea(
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
                child: RefreshIndicator(
                  onRefresh: () => controller.fetchDashboardData(),
                  color: brandBlue,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(controller),
                        const SizedBox(height: 32),
                        _buildEarningsCard(controller),
                        const SizedBox(height: 40),
                        Text(
                          "current_orders".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: brandDarkText,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildOrderList(controller),
                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return GetBuilder<HomeProviderController>(
      builder: (controller) {
        bool isHome = controller.currentIndex == 3;

        return Scaffold(
          backgroundColor: brandSurface,
          extendBody: true,
          body: isHome ? buildDashboard() : controller.pages[controller.currentIndex],
          bottomNavigationBar: _buildModernNavBar(controller),
        );
      },
    );
  }

  Widget _buildHeader(HomeProviderController controller) {
    return Obx(() {
      final name = controller.providerName.value.isNotEmpty
          ? controller.providerName.value
          : "provider".tr;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "welcome_user".trParams({'name': name}),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: brandDarkText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF34C759),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "online_status".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: brandMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
                  ],
                  border: Border.all(color: Colors.black.withOpacity(0.04)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: brandDarkText, size: 24),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Get.to(() => const ProviderNotificationsScreen());
                  },
                ),
              ),
              if (controller.unreadNotifications.value > 0)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: brandOrange,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      '${controller.unreadNotifications.value}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildEarningsCard(HomeProviderController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [brandDarkText, brandDarkText.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: brandDarkText.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  "monthly_earnings".tr,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Obx(() => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                controller.monthlyEarnings.value.toStringAsFixed(2),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  "currency".tr,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildOrderList(HomeProviderController controller) {
    return Obx(() {
      if (controller.currentOrders.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withOpacity(0.04)),
          ),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.check_circle_outline, color: brandMuted.withOpacity(0.5), size: 40),
                const SizedBox(height: 10),
                Text(
                  "no_current_orders".tr,
                  style: const TextStyle(fontFamily: 'Cairo', color: brandMuted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        children: controller.currentOrders.map((order) {
          final id = order['id']?.toString() ?? '';
          final price = (order['total'] ?? order['price'] ?? '0').toString();
          return _AnimatedOrderCard(
            onTap: () {
              HapticFeedback.lightImpact();
              if (!Get.isRegistered<ProviderOrdersController>()) {
                Get.put(ProviderOrdersController());
              }
              Get.to(() => ProviderOrderDetailsScreen(order: order));
            },
            orderId: id,
            price: price,
          );
        }).toList(),
      );
    });
  }

  Widget _buildModernNavBar(HomeProviderController controller) {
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
              _buildNavbarItem(index: 1, icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet_rounded, label: "profits".tr, controller: controller),
              _buildNavbarItem(index: 2, icon: Icons.assignment_outlined, activeIcon: Icons.assignment_rounded, label: "my_Orders".tr, controller: controller),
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
    required HomeProviderController controller,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        controller.changeTab(index);
      },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Builder(
        builder: (context) {
          final bool isActive = controller.currentIndex == index;
          final Color activeColor = brandBlue;
          final Color inactiveColor = brandMuted;

          return Column(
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
          );
        },
      ),
    );
  }
}

class _AnimatedOrderCard extends StatefulWidget {
  final VoidCallback onTap;
  final String orderId;
  final String price;

  const _AnimatedOrderCard({
    required this.onTap,
    required this.orderId,
    required this.price,
  });

  @override
  State<_AnimatedOrderCard> createState() => _AnimatedOrderCardState();
}

class _AnimatedOrderCardState extends State<_AnimatedOrderCard> {
  bool _isPressed = false;
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandDarkText = Color(0xFF1D1D1F);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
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
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: brandOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: brandOrange.withOpacity(0.2)),
                        ),
                        child: Text(
                          "new_order".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: brandOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        "#${widget.orderId}",
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w800,
                          color: brandDarkText,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(height: 1, color: Color(0xFFF5F5F7)),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "order_details".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          color: Color(0xFF86868B),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            widget.price,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w800,
                              color: brandDarkText,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "currency".tr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF86868B),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}