import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;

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

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: false);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _openWhatsApp() async {
    var whatsappUrl = Uri.parse("https://wa.me/972553197511");
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      print("cannot_open_whatsapp".tr);
    }
  }

  void _makePhoneCall() async {
    var phoneUrl = Uri.parse("tel:+972553197511");
    if (await canLaunchUrl(phoneUrl)) {
      await launchUrl(phoneUrl);
    } else {
      print("cannot_make_call".tr);
    }
  }

  @override
  Widget build(BuildContext context) {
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
          "support_and_help".tr,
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
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(flex: 2),

                      // Pulsing Headset Icon
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ...List.generate(3, (index) => _buildPulseRing(index, brandBlue)),
                            Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [brandBlue, brandBlue.withOpacity(0.8)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: brandBlue.withOpacity(0.4),
                                    blurRadius: 30,
                                    offset: const Offset(0, 15),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.headset_mic_rounded,
                                color: Colors.white,
                                size: 60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 56),

                      Text(
                        "contact_us_whatsapp".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: brandDarkText,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "we_are_here_to_help".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          color: brandMuted,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      _AnimatedContactButton(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          _openWhatsApp();
                        },
                        icon: Icons.chat_bubble_rounded,
                        text: "open_whatsapp".tr,
                        color: const Color(0xFF25D366),
                        isPrimary: true,
                      ),
                      
                      const SizedBox(height: 24),
                      
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.black.withOpacity(0.05), thickness: 1)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "or_call_us".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 13,
                                color: brandMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.black.withOpacity(0.05), thickness: 1)),
                        ],
                      ),
                      
                      const SizedBox(height: 24),

                      _AnimatedContactButton(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _makePhoneCall();
                        },
                        icon: Icons.phone_in_talk_rounded,
                        text: "+972 55 319 7511",
                        color: brandDarkText,
                        isPrimary: false,
                      ),

                      const Spacer(flex: 3),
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

  Widget _buildPulseRing(int index, Color color) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final double offset = index * 0.33;
        double progress = _pulseController.value - offset;
        if (progress < 0) progress += 1.0;
        
        final double scale = 1.0 + (progress * 1.2);
        final double opacity = (1.0 - progress).clamp(0.0, 1.0);
        
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color.withOpacity(0.4),
                  width: 2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedContactButton extends StatefulWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String text;
  final Color color;
  final bool isPrimary;

  const _AnimatedContactButton({
    required this.onTap,
    required this.icon,
    required this.text,
    required this.color,
    required this.isPrimary,
  });

  @override
  State<_AnimatedContactButton> createState() => _AnimatedContactButtonState();
}

class _AnimatedContactButtonState extends State<_AnimatedContactButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 64,
        decoration: BoxDecoration(
          color: widget.isPrimary ? widget.color : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: widget.isPrimary ? null : Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: widget.isPrimary 
                ? widget.color.withOpacity(_isPressed ? 0.15 : 0.3)
                : Colors.black.withOpacity(_isPressed ? 0.02 : 0.05),
              blurRadius: _isPressed ? 10 : 20,
              offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTapDown: (_) => setState(() => _isPressed = true),
            onTapUp: (_) => setState(() => _isPressed = false),
            onTapCancel: () => setState(() => _isPressed = false),
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: widget.isPrimary ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    widget.icon,
                    color: widget.isPrimary ? Colors.white : widget.color,
                    size: 24,
                  ),
                  if (widget.isPrimary) const SizedBox(width: 12),
                  Text(
                    widget.text,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: widget.isPrimary ? Colors.white : widget.color,
                      letterSpacing: widget.isPrimary ? 0 : 1,
                    ),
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