import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/class/status_request.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/country_code_picker.dart';
import '../../../controller/auth/signup_controller.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with SingleTickerProviderStateMixin {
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

          GetBuilder<SignUpController>(
            init: SignUpController(),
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
                      // Header Section
                      Row(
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
                                color: brandDarkText,
                                size: 18,
                              ),
                            ),
                            onPressed: () => Get.back(),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Create new account".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: brandDarkText,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Profile Picture Section
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: brandBlue.withOpacity(0.15),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                                border: Border.all(color: Colors.white, width: 4),
                                image: controller.userImage != null
                                    ? DecorationImage(
                                        image: FileImage(controller.userImage!),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: controller.userImage == null
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 48,
                                      color: brandMuted,
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.pickUserImage();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: brandBlue,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: brandBlue.withOpacity(0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          "add_profile_photo".tr,
                          style: const TextStyle(fontFamily: 'Cairo', color: brandMuted, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Role Selection (Segmented Control)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildRoleButton(
                                label: "customer".tr,
                                icon: Icons.person_rounded,
                                isActive: controller.selectedRole == 0,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.changeRole(0);
                                },
                              ),
                            ),
                            Expanded(
                              child: _buildRoleButton(
                                label: "provider".tr,
                                icon: Icons.local_shipping_rounded,
                                isActive: controller.selectedRole == 1,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.changeRole(1);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Input Fields Section
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                          border: Border.all(color: Colors.black.withOpacity(0.04)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildFieldLabel("name".tr + (controller.selectedRole == 1 ? " *" : "")),
                            _buildCustomTextField(
                              hint: "name".tr,
                              icon: Icons.person_outline_rounded,
                              controller: controller.nameController,
                            ),
                            const SizedBox(height: 20),

                            _buildFieldLabel("username".tr + (controller.selectedRole == 1 ? " *" : "")),
                            _buildCustomTextField(
                              hint: "username".tr,
                              icon: Icons.alternate_email_rounded,
                              controller: controller.userNameController,
                              textDirection: TextDirection.ltr,
                            ),
                            const SizedBox(height: 20),

                            _buildFieldLabel("phone_number".tr + " *"),
                            _buildPhoneTextField(controller),

                            if (controller.selectedRole == 1) ...[
                              const SizedBox(height: 20),
                              _buildFieldLabel("city".tr + " *"),
                              _buildCustomTextField(
                                hint: "city".tr,
                                icon: Icons.location_city_rounded,
                                controller: controller.cityController,
                              ),
                              const SizedBox(height: 20),
                              
                              _buildFieldLabel("service_type".tr + " *"),
                              _buildCustomTextField(
                                hint: "service_type".tr,
                                icon: Icons.design_services_rounded,
                                controller: controller.serviceTypeController,
                              ),
                              const SizedBox(height: 32),

                              Text(
                                "my_documents".tr,
                                style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: brandDarkText),
                              ),
                              const SizedBox(height: 16),

                              _buildFileUploadTile(
                                label: "national_id".tr + " *",
                                hasFile: controller.nationalIdPath != null,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.pickNationalId();
                                },
                              ),
                              const SizedBox(height: 12),

                              _buildFileUploadTile(
                                label: "commercial_register".tr + " *",
                                hasFile: controller.commercialRegisterPath != null,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.pickCommercialRegister();
                                },
                              ),
                              const SizedBox(height: 12),

                              _buildFileUploadTile(
                                label: "vehicle_photos".tr + " *",
                                hasFile: controller.vehiclePhotosPaths.isNotEmpty,
                                isMultiple: true,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.pickVehiclePhotos();
                                },
                              ),
                              const SizedBox(height: 12),

                              _buildFileUploadTile(
                                label: "certificates".tr + " (${"optional".tr})",
                                hasFile: controller.certificatesPaths.isNotEmpty,
                                isMultiple: true,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  controller.pickCertificates();
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),

                      _AnimatedSubmitButton(
                        isLoading: controller.statusRequest == StatusRequest.loading,
                        onPressed: () => controller.signUp(),
                        themeColor: brandBlue,
                        text: "signup".tr,
                      ),

                      const SizedBox(height: 32),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "already_have_an_account?".tr,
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
                              Get.back();
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: brandBlue,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(
                              "login".tr,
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

  Widget _buildPhoneTextField(SignUpController signUpController) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CountryCodePicker(
          selectedCode: signUpController.selectedCountryCode,
          onChanged: signUpController.setCountryCode,
          surfaceColor: brandSurface,
          textColor: brandDarkText,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildCustomTextField(
            hint: "5xxxxxxxx",
            icon: Icons.phone_iphone_rounded,
            controller: signUpController.phoneController,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              LengthLimitingTextInputFormatter(9),
              FilteringTextInputFormatter.digitsOnly,
            ],
            textDirection: TextDirection.ltr,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomTextField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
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
        controller: controller,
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

  Widget _buildRoleButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: isActive ? [
            BoxShadow(
              color: brandBlue.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ] : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isActive ? brandOrange : brandMuted),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                color: isActive ? brandBlue : brandMuted,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileUploadTile({
    required String label,
    required bool hasFile,
    bool isMultiple = false,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: hasFile ? const Color(0xFF34C759).withOpacity(0.05) : brandSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasFile ? const Color(0xFF34C759).withOpacity(0.3) : Colors.black.withOpacity(0.05),
          width: hasFile ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: hasFile ? const Color(0xFF34C759).withOpacity(0.1) : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: hasFile ? [] : [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
                        ]
                      ),
                      child: Icon(
                        isMultiple ? Icons.file_copy_rounded : Icons.insert_drive_file_rounded,
                        color: hasFile ? const Color(0xFF34C759) : brandMuted,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: hasFile ? brandDarkText : brandMuted,
                          fontSize: 14,
                          fontWeight: hasFile ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                hasFile ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                color: hasFile ? const Color(0xFF34C759) : brandMuted,
              ),
            ],
          ),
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
