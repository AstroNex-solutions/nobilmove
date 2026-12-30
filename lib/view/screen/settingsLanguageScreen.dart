import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/locale_controller.dart';

class SettingsLanguageScreen extends StatelessWidget {
  const SettingsLanguageScreen({super.key});

  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFF8F9FA);

  @override
  Widget build(BuildContext context) {
    final LocaleController controller = Get.isRegistered<LocaleController>()
        ? Get.find<LocaleController>()
        : Get.put(LocaleController());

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
          onPressed: () => Get.back(),
        ),
        title: Text(
          "app_language".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      brandOrange.withOpacity(0.08),
                      Colors.white,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: brandOrange.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: brandOrange.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.language_rounded,
                        color: brandOrange,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "choose_preferred_lang".tr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: brandDarkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "current_language_label".tr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: brandMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Language Cards List
              _buildLanguageCard(
                flag: "🇸🇦",
                title: "العربية",
                subtitle: "Arabic",
                langCode: "ar",
                isSelected: Get.locale?.languageCode == 'ar',
                onTap: () {
                  HapticFeedback.lightImpact();
                  controller.changeLang("ar");
                },
              ),

              const SizedBox(height: 14),

              _buildLanguageCard(
                flag: "🇺🇸",
                title: "English",
                subtitle: "English",
                langCode: "en",
                isSelected: Get.locale?.languageCode == 'en',
                onTap: () {
                  HapticFeedback.lightImpact();
                  controller.changeLang("en");
                },
              ),

              const SizedBox(height: 14),

              _buildLanguageCard(
                flag: "🇷🇺",
                title: "Русский",
                subtitle: "Russian",
                langCode: "ru",
                isSelected: Get.locale?.languageCode == 'ru',
                onTap: () {
                  HapticFeedback.lightImpact();
                  controller.changeLang("ru");
                },
              ),

              const SizedBox(height: 14),

              _buildLanguageCard(
                flag: "🇮🇱",
                title: "עברית",
                subtitle: "Hebrew",
                langCode: "he",
                isSelected: Get.locale?.languageCode == 'he',
                onTap: () {
                  HapticFeedback.lightImpact();
                  controller.changeLang("he");
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageCard({
    required String flag,
    required String title,
    required String subtitle,
    required String langCode,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return _AnimatedLanguageItem(
      flag: flag,
      title: title,
      subtitle: subtitle,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}

class _AnimatedLanguageItem extends StatefulWidget {
  final String flag;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnimatedLanguageItem({
    required this.flag,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_AnimatedLanguageItem> createState() => _AnimatedLanguageItemState();
}

class _AnimatedLanguageItemState extends State<_AnimatedLanguageItem> {
  bool _isPressed = false;
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.isSelected ? brandOrange : const Color(0xFFE5E5EA),
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isSelected
                    ? brandOrange.withOpacity(0.12)
                    : Colors.black.withOpacity(0.03),
                blurRadius: widget.isSelected ? 16 : 8,
                offset: widget.isSelected ? const Offset(0, 4) : const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Flag Container
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? brandOrange.withOpacity(0.1)
                      : const Color(0xFFF5F5F7),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.flag,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 16),

              // Title & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: brandDarkText,
                        fontSize: 16,
                        fontWeight: widget.isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: brandMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Radio / Check Indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isSelected ? brandOrange : Colors.transparent,
                  border: Border.all(
                    color: widget.isSelected ? brandOrange : const Color(0xFFC7C7CC),
                    width: widget.isSelected ? 0 : 1.5,
                  ),
                ),
                child: widget.isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
