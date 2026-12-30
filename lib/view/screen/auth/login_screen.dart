import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/routes.dart';
import '../../../controller/auth/login_controller.dart';
import '../../../core/class/status_request.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/country_code_picker.dart';
import 'package:flutter/services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;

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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: brandSurface,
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

          GetBuilder<LoginController>(
            init: LoginController(),
            builder: (controller) => SafeArea(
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
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      const SizedBox(height: 36),
                      Center(
                        child: Hero(
                          tag: 'app_logo',
                          child: Container(
                            width: 112,
                            height: 112,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: brandBlue.withOpacity(0.10),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              "assets/images/logo.png",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Welcome back".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: brandDarkText,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Please login to your account to continue".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          color: brandMuted,
                          height: 1.5,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 36),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: brandBlue.withOpacity(0.06),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildFieldLabel("phone_number".tr),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CountryCodePicker(
                                  selectedCode: controller.selectedCountryCode,
                                  onChanged: controller.setCountryCode,
                                  surfaceColor: brandSurface,
                                  textColor: brandDarkText,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildCustomTextField(
                                    hint: "5xxxxxxxx",
                                    icon: Icons.phone_iphone_rounded,
                                    textController: controller.phoneNumber,
                                    keyboardType: TextInputType.phone,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(9),
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    textDirection: TextDirection.ltr,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 32),

                      _AnimatedSubmitButton(
                        isLoading: controller.statusRequest == StatusRequest.loading,
                        onPressed: () => controller.login(),
                        themeColor: brandOrange,
                        text: "login".tr,
                      ),

                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "don't_have_an_account?".tr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: brandMuted,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              Navigator.pushNamed(context, AppRoutes.signUp);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: brandBlue,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(
                              "signup".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: brandBlue,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          "By logging in, you agree to our Terms of Service and Privacy Policy.".tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: brandMuted,
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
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

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 4, left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: brandDarkText,
        ),
      ),
    );
  }

  Widget _buildCustomTextField({
    required String hint,
    required IconData icon,
    required TextEditingController textController,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextDirection? textDirection,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: TextFormField(
        controller: textController,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textDirection: textDirection,
        style: const TextStyle(
          fontFamily: 'Cairo',
          color: brandDarkText,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Cairo',
            color: brandMuted.withOpacity(0.7),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: brandMuted, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }
}

class _AnimatedSubmitButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final Color themeColor;
  final String text;

  const _AnimatedSubmitButton({
    Key? key,
    required this.isLoading,
    required this.onPressed,
    required this.themeColor,
    required this.text,
  }) : super(key: key);

  @override
  State<_AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<_AnimatedSubmitButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: widget.isLoading 
              ? [widget.themeColor.withOpacity(0.6), widget.themeColor.withOpacity(0.6)]
              : [widget.themeColor, widget.themeColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.themeColor.withOpacity(_isPressed || widget.isLoading ? 0.15 : 0.35),
              blurRadius: _isPressed ? 10 : 20,
              offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: widget.isLoading ? null : (_) => setState(() => _isPressed = true),
            onTapUp: widget.isLoading ? null : (_) => setState(() => _isPressed = false),
            onTapCancel: widget.isLoading ? null : () => setState(() => _isPressed = false),
            onTap: widget.isLoading ? null : () {
              HapticFeedback.mediumImpact();
              widget.onPressed();
            },
            borderRadius: BorderRadius.circular(20),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: widget.isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.text,
                      style: const TextStyle(
                        fontFamily: 'Cairo', 
                        fontSize: 16, 
                        fontWeight: FontWeight.w800, 
                        color: Colors.white, 
                        letterSpacing: 0.5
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