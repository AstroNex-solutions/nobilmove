import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:nobilmove_customer/core/services/local_storage.dart';
import 'package:nobilmove_customer/data/datasource/remote/linkapi.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;

  // Unified Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFFBFBFD);

  bool _isLoading = true;
  Map<String, dynamic>? _providerData;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeController.forward();
    _fetchDocuments();
  }

  Future<void> _fetchDocuments() async {
    try {
      setState(() => _isLoading = true);
      final token = LocalStorage.getToken();
      final res = await http.get(
        Uri.parse(AppLink.profileProvider),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (res.statusCode == 200) {
        setState(() {
          _providerData = jsonDecode(res.body);
        });
      }
    } catch (e) {
      print("Error loading provider documents: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getDocumentStatus(bool hasDocument) {
    if (!hasDocument) return "missing";
    final providerStatus = (_providerData?['status'] ?? 'Pending').toString();
    if (providerStatus == 'Approved') return "approved";
    if (providerStatus == 'Rejected') return "rejected";
    return "pending";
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

    dynamic docs = _providerData?['documentsPath'];
    if (docs is String) {
      try {
        docs = jsonDecode(docs);
      } catch (_) {}
    }

    final bool hasNationalId = docs is Map ? (docs['nationalId'] != null) : false;
    final bool hasCommercialReg = docs is Map ? (docs['commercialRegister'] != null) : false;
    final bool hasVehiclePhotos = docs is Map ? (docs['vehiclePhotos'] is List && (docs['vehiclePhotos'] as List).isNotEmpty) : false;
    final bool hasCertificates = docs is Map ? (docs['certificates'] is List && (docs['certificates'] as List).isNotEmpty) : false;

    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: brandSurface.withOpacity(0.9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(isRtl ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_new_rounded, color: brandDarkText),
          onPressed: () {
            HapticFeedback.lightImpact();
            Get.back();
          },
        ),
        centerTitle: true,
        title: Text(
          "my_documents".tr,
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: brandBlue))
                : FadeTransition(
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
                        onRefresh: _fetchDocuments,
                        color: brandBlue,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                          children: [
                            Text(
                              "please_ensure_documents_valid".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 15,
                                color: brandMuted,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 32),
                            
                            _AnimatedDocumentCard(
                              title: "national_id".tr,
                              status: _getDocumentStatus(hasNationalId),
                              icon: Icons.badge_outlined,
                              onTap: () => HapticFeedback.lightImpact(),
                            ),
                            
                            _AnimatedDocumentCard(
                              title: "commercial_register".tr,
                              status: _getDocumentStatus(hasCommercialReg),
                              icon: Icons.drive_eta_outlined,
                              onTap: () => HapticFeedback.lightImpact(),
                            ),

                            _AnimatedDocumentCard(
                              title: "vehicle_photos".tr,
                              status: _getDocumentStatus(hasVehiclePhotos),
                              icon: Icons.directions_car_outlined,
                              onTap: () => HapticFeedback.lightImpact(),
                            ),

                            _AnimatedDocumentCard(
                              title: "certificates".tr,
                              status: _getDocumentStatus(hasCertificates),
                              icon: Icons.description_outlined,
                              onTap: () => HapticFeedback.lightImpact(),
                            ),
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

class _AnimatedDocumentCard extends StatefulWidget {
  final String title;
  final String status;
  final IconData icon;
  final VoidCallback onTap;

  const _AnimatedDocumentCard({
    required this.title,
    required this.status,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_AnimatedDocumentCard> createState() => _AnimatedDocumentCardState();
}

class _AnimatedDocumentCardState extends State<_AnimatedDocumentCard> {
  bool _isPressed = false;
  static const Color brandDarkText = Color(0xFF1D1D1F);

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (widget.status) {
      case 'approved':
        statusColor = const Color(0xFF34C759);
        statusText = "doc_approved".tr;
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'pending':
        statusColor = const Color(0xFFFF9933);
        statusText = "doc_under_review".tr;
        statusIcon = Icons.hourglass_top_rounded;
        break;
      case 'missing':
        statusColor = Colors.red;
        statusText = "doc_required".tr;
        statusIcon = Icons.error_outline_rounded;
        break;
      default:
        statusColor = Colors.grey;
        statusText = "doc_unknown".tr;
        statusIcon = Icons.help_outline_rounded;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isPressed ? 0.02 : 0.04),
                blurRadius: _isPressed ? 10 : 20,
                offset: _isPressed ? const Offset(0, 4) : const Offset(0, 8),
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(widget.icon, color: statusColor, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: brandDarkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(statusIcon, color: statusColor, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.04),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_ios_new_rounded
                            : Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: const Color(0xFF86868B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
