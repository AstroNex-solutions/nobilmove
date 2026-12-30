import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../locale_controller.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    LocaleController controller = Get.put(LocaleController());

    // Define colors for the serene design
    const Color primaryColor = Color.fromARGB(255, 235, 134, 27); // A gentle violet
    const Color accentColor = Color.fromARGB(255, 31, 106, 187); // A subtle teal
    const Color backgroundColorStart = Color(0xFFF7F7F7); // Very light grey
    const Color backgroundColorEnd = Colors.white; // White

    return Scaffold(
      backgroundColor: backgroundColorEnd,
      body: Stack(
        children: [
          // Gentle gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [backgroundColorStart, backgroundColorEnd],
              ),
            ),
          ),
          
          // Subtler top-right circle decorative element
          Positioned(
            top: -150,
            right: -150,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primaryColor.withOpacity(0.08),
                    primaryColor.withOpacity(0.01),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Softer logo presentation
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.1),
                          blurRadius: 60,
                          spreadRadius: 15,
                        ),
                      ],
                    ),
                    child: const Image(
                      image: AssetImage("assets/images/logo.png"),
                      width: 200, // Reduced slightly for better balance
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Refined text colors
                  const Text(
                    "Select Language",
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 30, // Increased slightly
                      fontWeight: FontWeight.bold, // Adjusted
                      letterSpacing: 0.5, // Reduced spacing
                    ),
                  ),
                  const Text(
                    "اختر اللغة المناسبة للتطبيق",
                    style: TextStyle(
                      color: Color(0xFF4A4A4A), // Darker, softer grey
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  const SizedBox(height: 50),

                  // Language buttons - flags removed, icons added
                  _buildElegantButton(
                    title: "العربية",
                    subtitle: "Arabic",
                    icon: "ع", // Simple letter icon
                    onPressed: () => controller.changeLang("ar"),
                    primaryColor: primaryColor,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 18),

                  _buildElegantButton(
                    title: "English",
                    subtitle: "English",
                    icon: "E", // Simple letter icon
                    onPressed: () => controller.changeLang("en"),
                    primaryColor: primaryColor,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 18),

                  _buildElegantButton(
                    title: "Русский",
                    subtitle: "Russian",
                    icon: "Р", // Simple letter icon
                    onPressed: () => controller.changeLang("ru"),
                    primaryColor: primaryColor,
                    accentColor: accentColor,
                  ),
                  const SizedBox(height: 18),

                  _buildElegantButton(
                    title: "עברית",
                    subtitle: "Hebrew",
                    icon: "ע", // Simple letter icon
                    onPressed: () => controller.changeLang("he"),
                    primaryColor: primaryColor,
                    accentColor: accentColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // A more elegant button design
  Widget _buildElegantButton({
    required String title,
    required String subtitle,
    required String icon,
    required VoidCallback onPressed,
    required Color primaryColor,
    required Color accentColor,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: primaryColor.withOpacity(0.05), width: 1),
        ),
        child: Row(
          children: [
            // Circular icon container with single letter
            Container(
              height: 50,
              width: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [primaryColor.withOpacity(0.1), primaryColor.withOpacity(0.02)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Text(
                icon,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: primaryColor.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(width: 20),
            // Text labels
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF2D2D2D), // Deep dark grey
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2), // Spacing between title and subtitle
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF757575), // Medium grey
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Forward arrow icon with accent color
            Icon(
              Icons.chevron_right_rounded,
              color: accentColor.withOpacity(0.8),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}