import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderNotificationsController.dart';
import 'package:nobilmove_customer/controller/home_provider_controller.dart';

class ProviderNotificationsScreen extends StatefulWidget {
  const ProviderNotificationsScreen({super.key});

  @override
  State<ProviderNotificationsScreen> createState() => _ProviderNotificationsScreenState();
}

class _ProviderNotificationsScreenState extends State<ProviderNotificationsScreen> {
  final ProviderNotificationsController controller = Get.put(ProviderNotificationsController());

  // Unified Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFF8F9FA);

  IconData _getNotificationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'order_update':
        return Icons.assignment_rounded;
      case 'payment':
        return Icons.account_balance_wallet_rounded;
      case 'offer':
        return Icons.local_offer_rounded;
      case 'general':
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type.toLowerCase()) {
      case 'order_update':
        return brandBlue;
      case 'payment':
        return const Color(0xFF34C759);
      case 'offer':
        return brandOrange;
      case 'general':
      default:
        return Colors.amber.shade800;
    }
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '';
    try {
      final date = DateTime.parse(rawDate).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inMinutes < 60) {
        final mins = difference.inMinutes;
        return mins <= 1 ? "just_now".tr : "$mins ${"minutes_ago".tr}";
      } else if (difference.inHours < 24) {
        final hours = difference.inHours;
        return "$hours ${"hours_ago".tr}";
      } else if (difference.inDays < 7) {
        final days = difference.inDays;
        return "$days ${"days_ago".tr}";
      } else {
        return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      }
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final bool isArabic = (Get.locale?.languageCode ?? 'ar') == 'ar';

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
          "notifications".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Obx(() {
            if (controller.notifications.isEmpty) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                controller.markAllAsRead();
              },
              icon: const Icon(Icons.done_all_rounded, size: 18, color: brandBlue),
              label: Text(
                "mark_all_read".tr,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: brandBlue,
                ),
              ),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: brandBlue));
        }

        if (controller.notifications.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchNotifications(),
          color: brandBlue,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: controller.notifications.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final notif = controller.notifications[index];
              final bool isRead = notif['isRead'] == true || notif['isRead'] == 1;
              final String type = notif['notificationType']?.toString() ?? 'general';
              final Color iconColor = _getNotificationColor(type);
              final IconData icon = _getNotificationIcon(type);

              final String title = isArabic
                  ? (notif['titleAr'] ?? notif['titleEn'] ?? '')
                  : (notif['titleEn'] ?? notif['titleAr'] ?? '');

              final String message = isArabic
                  ? (notif['messageAr'] ?? notif['messageEn'] ?? '')
                  : (notif['messageEn'] ?? notif['messageAr'] ?? '');

              final String timeAgo = _formatDate(notif['createdAt']?.toString());

              return _AnimatedNotificationCard(
                title: title,
                message: message,
                timeAgo: timeAgo,
                isRead: isRead,
                icon: icon,
                iconColor: iconColor,
                onTap: () {
                  HapticFeedback.lightImpact();
                  final id = notif['id'];
                  if (id != null) {
                    controller.markAsRead(int.parse(id.toString()));
                  }

                  // Deep link handling (e.g. order update navigates to orders)
                  if (type == 'order_update' && Get.isRegistered<HomeProviderController>()) {
                    Get.back();
                    Get.find<HomeProviderController>().changeTab(2); // Orders tab
                  }
                },
              );
            },
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: () => controller.fetchNotifications(),
      color: brandBlue,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.22),
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: brandBlue.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_off_outlined,
                    size: 60,
                    color: brandBlue,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "no_notifications_currently".tr,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: brandDarkText,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: Text(
                    "notifications_empty_desc".tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: brandMuted,
                    ),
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

class _AnimatedNotificationCard extends StatefulWidget {
  final String title;
  final String message;
  final String timeAgo;
  final bool isRead;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _AnimatedNotificationCard({
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.isRead,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  State<_AnimatedNotificationCard> createState() => _AnimatedNotificationCardState();
}

class _AnimatedNotificationCardState extends State<_AnimatedNotificationCard> {
  bool _isPressed = false;
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandOrange = Color(0xFFFF9933);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isRead ? Colors.white : const Color(0xFFFFFDF9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isRead ? const Color(0xFFE5E5EA) : brandOrange.withOpacity(0.35),
              width: widget.isRead ? 1 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isRead
                    ? Colors.black.withOpacity(0.02)
                    : brandOrange.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: widget.iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(widget.icon, color: widget.iconColor, size: 22),
              ),
              const SizedBox(width: 14),

              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 15,
                              fontWeight: widget.isRead ? FontWeight.w700 : FontWeight.w800,
                              color: brandDarkText,
                            ),
                          ),
                        ),
                        if (!widget.isRead) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: brandOrange,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.message,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6E6E73),
                        height: 1.4,
                      ),
                    ),
                    if (widget.timeAgo.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.timeAgo,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: brandMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
