import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/profile_controller.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;

  // Unified Light Theme Palette
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandOrangeDark = Color(0xFFFF7A00);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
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
    final ProfileController controller = Get.put(ProfileController());
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withOpacity(0.04),
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: Icon(
                  isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
                  color: brandDarkText,
                  size: 20,
                ),
                onPressed: () => Get.back(),
              )
            : null,
        title: Text(
          "profile".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Ambient Background Gradients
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
                    brandOrange.withOpacity(0.08),
                    brandOrange.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -screenWidth * 0.2,
            left: isRtl ? -screenWidth * 0.25 : null,
            right: isRtl ? null : -screenWidth * 0.25,
            child: Container(
              width: screenWidth * 0.85,
              height: screenWidth * 0.85,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    brandBlue.withOpacity(0.06),
                    brandBlue.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeController,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.04),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _fadeController,
                  curve: Curves.easeOutCubic,
                )),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ======================== HERO PROFILE CARD ========================
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: const Color(0xFFE5E5EA)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Avatar with Glow & Ring
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: brandOrange.withOpacity(0.2),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: brandOrange.withOpacity(0.35),
                                      width: 2.5,
                                    ),
                                  ),
                                  child: Obx(() {
                                    if (controller.imageUrl.value.isNotEmpty) {
                                      return CircleAvatar(
                                        radius: 54,
                                        backgroundColor: const Color(0xFFF5F5F7),
                                        backgroundImage: NetworkImage(controller.imageUrl.value),
                                      );
                                    } else {
                                      return const CircleAvatar(
                                        radius: 54,
                                        backgroundColor: Color(0xFFF5F5F7),
                                        backgroundImage: AssetImage("assets/images/user_placeholder.png"),
                                      );
                                    }
                                  }),
                                ),
                                // Edit Profile Quick Floating Button
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    Get.toNamed(AppRoutes.editProfile);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [brandOrange, brandOrangeDark],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 2.5),
                                      boxShadow: [
                                        BoxShadow(
                                          color: brandOrange.withOpacity(0.35),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.edit_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Name
                            Obx(() => Text(
                              controller.name.value.isNotEmpty ? controller.name.value : "customer".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: brandDarkText,
                                letterSpacing: -0.4,
                              ),
                            )),

                            const SizedBox(height: 6),

                            // Phone Number Pill
                            Obx(() => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F7),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFE5E5EA)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.phone_rounded,
                                    size: 14,
                                    color: brandMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    controller.phoneNumber.value,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: brandMuted,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ======================== OPTIONS CARD ========================
                      Container(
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
                            // 1. Edit Profile Data
                            _AnimatedProfileOption(
                              icon: Icons.person_rounded,
                              iconColor: brandOrange,
                              iconBgColor: brandOrange.withOpacity(0.12),
                              title: "view_profile_data".tr,
                              subtitle: "edit_profile_data".tr,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Get.toNamed(AppRoutes.editProfile);
                              },
                            ),

                            const Divider(height: 1, indent: 70, endIndent: 20, color: Color(0xFFF2F2F7)),

                            // 2. Language Selection
                            _AnimatedProfileOption(
                              icon: Icons.language_rounded,
                              iconColor: brandBlue,
                              iconBgColor: brandBlue.withOpacity(0.12),
                              title: "app_language".tr,
                              subtitle: "choose_preferred_lang".tr,
                              trailingBadge: _buildLanguageBadge(),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Get.toNamed(AppRoutes.selectLanguage);
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ======================== LOGOUT BUTTON ========================
                      _AnimatedLogoutCard(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          _showLogoutConfirmDialog(context, controller);
                        },
                      ),

                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageBadge() {
    final langCode = Get.locale?.languageCode ?? 'ar';
    String langName = "العربية";
    String flag = "🇸🇦";

    if (langCode == 'en') {
      langName = "English";
      flag = "🇺🇸";
    } else if (langCode == 'ru') {
      langName = "Русский";
      flag = "🇷🇺";
    } else if (langCode == 'he') {
      langName = "עברית";
      flag = "🇮🇱";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: brandOrange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(flag, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            langName,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: brandOrangeDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmDialog(BuildContext context, ProfileController controller) async {
    final bool? confirm = await AppDialogs.showConfirmDialog(
      title: "logout".tr,
      message: "confirm_logout".tr,
      confirmText: "logout".tr,
      cancelText: "cancel".tr,
      isDestructive: true,
      icon: Icons.logout_rounded,
    );
    if (confirm == true) {
      controller.logout();
    }
  }
}

class _AnimatedProfileOption extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String? subtitle;
  final Widget? trailingBadge;
  final VoidCallback onTap;

  const _AnimatedProfileOption({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    this.subtitle,
    this.trailingBadge,
    required this.onTap,
  });

  @override
  State<_AnimatedProfileOption> createState() => _AnimatedProfileOptionState();
}

class _AnimatedProfileOptionState extends State<_AnimatedProfileOption> {
  bool _isPressed = false;
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                // Icon Box
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.iconBgColor,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(widget.icon, color: widget.iconColor, size: 22),
                ),
                const SizedBox(width: 14),

                // Title & Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: brandDarkText,
                        ),
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle!,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: brandMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Trailing item / arrow
                if (widget.trailingBadge != null) ...[
                  widget.trailingBadge!,
                  const SizedBox(width: 8),
                ],
                Icon(
                  isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: const Color(0xFFC7C7CC),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedLogoutCard extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedLogoutCard({required this.onTap});

  @override
  State<_AnimatedLogoutCard> createState() => _AnimatedLogoutCardState();
}

class _AnimatedLogoutCardState extends State<_AnimatedLogoutCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.logout_rounded, color: Colors.red, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "logout".tr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "logout_subtitle".tr,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.red,
              ),
            ],
          ),
        ),
      ),
    );
  }
}