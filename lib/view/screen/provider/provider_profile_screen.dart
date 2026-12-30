import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderProfileController.dart';
import 'package:nobilmove_customer/core/functions/app_dialogs.dart';
import 'package:nobilmove_customer/view/screen/provider/DocumentsScreen.dart';

class ProviderProfileScreen extends StatefulWidget {
  const ProviderProfileScreen({super.key});

  @override
  State<ProviderProfileScreen> createState() => _ProviderProfileScreenState();
}

class _ProviderProfileScreenState extends State<ProviderProfileScreen> with SingleTickerProviderStateMixin {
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
    final ProviderProfileController controller = Get.put(ProviderProfileController());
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
          "profile".tr,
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
                  colors: [brandOrange.withOpacity(0.12), brandOrange.withOpacity(0.0)],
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
                  colors: [brandBlue.withOpacity(0.12), brandBlue.withOpacity(0.0)],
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
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),

                      // Profile Picture Section
                      Center(
                        child: Container(
                          height: 130,
                          width: 130,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: brandOrange.withOpacity(0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: const CircleAvatar(
                            radius: 60,
                            backgroundColor: Color(0xFFFAFAFA),
                            backgroundImage: AssetImage("assets/images/user_placeholder.png"),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      Obx(() => Text(
                        controller.name.value,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: brandDarkText,
                          letterSpacing: -0.5,
                        ),
                      )),
                      const SizedBox(height: 4),
                      Obx(() => Text(
                        "@${controller.userName.value}",
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: brandMuted,
                          letterSpacing: 1,
                        ),
                      )),

                      const SizedBox(height: 48),

                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 24, offset: const Offset(0, 8)),
                          ],
                          border: Border.all(color: Colors.black.withOpacity(0.04)),
                        ),
                        child: Column(
                          children: [
                            _AnimatedProviderProfileOption(
                              icon: Icons.document_scanner_outlined,
                              title: "my_documents".tr,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Get.to(() => const DocumentsScreen());
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFF5F5F7)),
                            _AnimatedProviderProfileOption(
                              icon: Icons.language_rounded,
                              title: "app_language".tr,
                              trailingText: "current_language_label".tr,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                controller.openLanguagePicker();
                              },
                            ),
                            const Divider(height: 1, color: Color(0xFFF5F5F7)),
                            _AnimatedProviderProfileOption(
                              icon: Icons.headset_mic_outlined,
                              title: "technical_support".tr,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                controller.goToSupport();
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      _AnimatedProviderProfileOption(
                        icon: Icons.logout_rounded,
                        title: "logout".tr,
                        isDestructive: true,
                        onTap: () async {
                          HapticFeedback.mediumImpact();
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
                        },
                      ),
                      
                      const SizedBox(height: 48),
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
}

class _AnimatedProviderProfileOption extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;
  final bool isDestructive;

  const _AnimatedProviderProfileOption({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
    this.isDestructive = false,
  });

  @override
  State<_AnimatedProviderProfileOption> createState() => _AnimatedProviderProfileOptionState();
}

class _AnimatedProviderProfileOptionState extends State<_AnimatedProviderProfileOption> {
  bool _isPressed = false;
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandDarkText = Color(0xFF1D1D1F);

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          color: widget.isDestructive ? Colors.white : Colors.transparent,
          borderRadius: widget.isDestructive ? BorderRadius.circular(24) : BorderRadius.zero,
          boxShadow: widget.isDestructive ? [
            BoxShadow(
              color: Colors.black.withOpacity(_isPressed ? 0.02 : 0.03),
              blurRadius: _isPressed ? 10 : 24,
              offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
            )
          ] : null,
          border: widget.isDestructive ? Border.all(color: Colors.red.withOpacity(0.2)) : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onTap,
            borderRadius: widget.isDestructive ? BorderRadius.circular(24) : BorderRadius.zero,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: widget.isDestructive ? 20 : 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.isDestructive ? Colors.red.withOpacity(0.1) : brandOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.isDestructive ? Colors.red : brandOrange,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: widget.isDestructive ? Colors.red : brandDarkText,
                      ),
                    ),
                  ),
                  if (widget.trailingText != null) ...[
                    Text(
                      widget.trailingText!,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF86868B),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (!widget.isDestructive)
                    Icon(
                      isRtl ? Icons.arrow_back_ios_new_rounded : Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: const Color(0xFF86868B),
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