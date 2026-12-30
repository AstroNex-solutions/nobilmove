import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nobilmove_customer/controller/EditProfileController.dart';
import 'package:nobilmove_customer/routes.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandOrangeDark = Color(0xFFFF7A00);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    final EditProfileController controller = Get.put(EditProfileController());
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withOpacity(0.04),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded,
            color: brandDarkText,
            size: 20,
          ),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Get.back();
            } else {
              Get.offNamed(AppRoutes.home);
            }
          },
        ),
        title: Text(
          "edit_profile_data".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: brandOrange),
          );
        }

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Avatar Card Section
              Center(
                child: Column(
                  children: [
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
                                color: brandOrange.withOpacity(0.18),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: brandOrange.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Obx(() {
                            if (controller.selectedImageFile.value != null) {
                              return CircleAvatar(
                                radius: 52,
                                backgroundColor: const Color(0xFFF2F2F7),
                                backgroundImage: FileImage(controller.selectedImageFile.value!),
                              );
                            } else if (controller.imageUrl.value.isNotEmpty) {
                              return CircleAvatar(
                                radius: 52,
                                backgroundColor: const Color(0xFFF2F2F7),
                                backgroundImage: NetworkImage(controller.imageUrl.value),
                              );
                            } else {
                              return const CircleAvatar(
                                radius: 52,
                                backgroundColor: Color(0xFFF2F2F7),
                                backgroundImage: AssetImage("assets/images/user_placeholder.png"),
                              );
                            }
                          }),
                        ),
                        // Floating Camera Edit Button
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _showImageSourceBottomSheet(context, controller);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(9),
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
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "add_profile_photo".tr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: brandMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Form Container Card
              Container(
                padding: const EdgeInsets.all(22),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Phone Number (Read-only)
                    _buildLabel("phone_number".tr, icon: Icons.phone_android_rounded),
                    _buildDisabledField(controller.phoneNumber.value, Icons.phone_rounded),
                    const SizedBox(height: 22),

                    // 3. Full Name
                    _buildLabel("name".tr, icon: Icons.person_outline_rounded),
                    _buildInputField(
                      controller: controller.nameController,
                      hint: "enter_your_name".tr,
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 22),

                    // 4. Username
                    _buildLabel("username".tr, icon: Icons.alternate_email_rounded),
                    _buildInputField(
                      controller: controller.userNameController,
                      hint: "enter_username".tr,
                      icon: Icons.person_outline_rounded,
                    ),
                    const SizedBox(height: 22),

                    // 5. Default Language
                    _buildLabel("language".tr, icon: Icons.language_rounded),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE5E5EA)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.selectedLanguage.value,
                          dropdownColor: Colors.white,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: brandOrange),
                          isExpanded: true,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: brandDarkText,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'ar', child: Text("🇸🇦 العربية")),
                            DropdownMenuItem(value: 'en', child: Text("🇺🇸 English")),
                            DropdownMenuItem(value: 'ru', child: Text("🇷🇺 Русский")),
                            DropdownMenuItem(value: 'he', child: Text("🇮🇱 עברית")),
                          ],
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              controller.selectedLanguage.value = newValue;
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 6. Save Button
              Container(
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [brandOrange, brandOrangeDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: brandOrange.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: controller.isSaving.value
                      ? null
                      : () {
                          HapticFeedback.mediumImpact();
                          controller.updateProfileData();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          "save_changes".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  void _showImageSourceBottomSheet(BuildContext context, EditProfileController controller) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "add_profile_photo".tr,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: brandDarkText,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: brandOrange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: brandOrange, size: 22),
                  ),
                  title: Text(
                    "gallery".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: brandDarkText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  onTap: () {
                    Get.back();
                    controller.pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: brandOrange.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: brandOrange, size: 22),
                  ),
                  title: Text(
                    "camera".tr,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      color: brandDarkText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  onTap: () {
                    Get.back();
                    controller.pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: brandMuted),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: brandDarkText,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontFamily: 'Cairo',
        color: brandDarkText,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Cairo',
          color: Color(0xFFC7C7CC),
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: brandMuted, size: 20),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandOrange, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDisabledField(String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Row(
        children: [
          Icon(icon, color: brandMuted, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: brandMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE5E5EA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.lock_rounded, size: 12, color: brandMuted),
                SizedBox(width: 4),
                Text(
                  "مغلق",
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: brandMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}