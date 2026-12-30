import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/routes.dart';

class OrderSuccessScreen extends StatefulWidget {
  final Map<String, dynamic> apiData;
  const OrderSuccessScreen({Key? key, required this.apiData}) : super(key: key);

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen> with TickerProviderStateMixin {
  bool _isLoading = true;
  late AnimationController _loadingController;
  late AnimationController _successController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final Color brandBlue = const Color(0xFF0066CC);
  final Color brandOrange = const Color(0xFFFF9933);
  final Color brandSurface = const Color(0xFFFBFBFD);
  final Color brandDarkText = const Color(0xFF1D1D1F);
  final Color brandMuted = const Color(0xFF86868B);

  @override
  void initState() {
    super.initState();
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.4, 0.8, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _successController,
      curve: const Interval(0.4, 0.8, curve: Curves.easeOutCubic),
    ));

    _sendDataToBackend();
  }

  @override
  void dispose() {
    _loadingController.dispose();
    _successController.dispose();
    super.dispose();
  }

  Future<void> _sendDataToBackend() async {
    await Future.delayed(const Duration(seconds: 3)); 
    if (mounted) {
      setState(() {
        _isLoading = false; 
      });
      HapticFeedback.heavyImpact();
      _successController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandSurface,
      body: Stack(
        children: [
          // ======================== BACKGROUND ========================
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _isLoading ? 0.3 : 0.8,
              duration: const Duration(milliseconds: 800),
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      const Color(0xFF34C759).withOpacity(0.08),
                      brandSurface,
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 800),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _isLoading ? _buildLoadingState() : _buildSuccessState(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      key: const ValueKey('loading'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: brandBlue.withOpacity(0.05),
                  ),
                ),
                RotationTransition(
                  turns: _loadingController,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: brandBlue.withOpacity(0.15), width: 3),
                    ),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(brandBlue),
                      strokeWidth: 4,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
                Icon(Icons.cloud_upload_rounded, size: 40, color: brandBlue),
              ],
            ),
            const SizedBox(height: 48),
            Text(
              "Your request is being confirmed...".tr,
              style: TextStyle(
                fontFamily: 'Cairo', 
                fontSize: 22, 
                fontWeight: FontWeight.w800, 
                color: brandDarkText,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              "Your request is being processed and your account is being professionally created in Noble Move.".tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15, 
                color: brandMuted, 
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState(BuildContext context) {
    return Center(
      key: const ValueKey('success'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            
            ScaleTransition(
              scale: _scaleAnimation,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Pulse Rings
                  ...List.generate(3, (index) => _buildPulseRing(index)),
                  
                  // Main Icon
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Color(0xFF34C759), Color(0xFF2DB34A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF34C759).withOpacity(0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 56),

            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    Text(
                      "Your request has been successfully submitted!".tr,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 26, 
                        fontWeight: FontWeight.w800, 
                        color: brandDarkText,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Congratulations, your account has been registered and your request is now being routed to the nearest available car or service provider in Noble Move.".tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          color: brandMuted, 
                          fontSize: 15,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const Spacer(),

            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: _AnimatedPrimaryButton(
                  themeColor: brandBlue,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Get.offAllNamed(AppRoutes.home);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPulseRing(int index) {
    return AnimatedBuilder(
      animation: _successController,
      builder: (context, child) {
        final double progress = (_successController.value - (index * 0.1)).clamp(0.0, 1.0);
        final double scale = 1.0 + (progress * 1.5);
        final double opacity = (1.0 - progress).clamp(0.0, 1.0);
        
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF34C759).withOpacity(0.5),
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

class _AnimatedPrimaryButton extends StatefulWidget {
  final Color themeColor;
  final VoidCallback onPressed;

  const _AnimatedPrimaryButton({
    Key? key,
    required this.themeColor,
    required this.onPressed,
  }) : super(key: key);

  @override
  State<_AnimatedPrimaryButton> createState() => _AnimatedPrimaryButtonState();
}

class _AnimatedPrimaryButtonState extends State<_AnimatedPrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      child: Container(
        height: 60,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [widget.themeColor, widget.themeColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.themeColor.withOpacity(_isPressed ? 0.15 : 0.35),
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
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Go to the main page".tr,
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.5),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.home_rounded, color: Colors.white, size: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}