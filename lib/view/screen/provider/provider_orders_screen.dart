import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nobilmove_customer/controller/Provider/ProviderOrdersController.dart';
import 'package:nobilmove_customer/view/screen/provider/provider_order_details_screen.dart';

class ProviderOrdersScreen extends StatefulWidget {
  const ProviderOrdersScreen({super.key});

  @override
  State<ProviderOrdersScreen> createState() => _ProviderOrdersScreenState();
}

class _ProviderOrdersScreenState extends State<ProviderOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ProviderOrdersController controller = Get.put(ProviderOrdersController());

  // Unified Theme Colors
  static const Color brandOrange = Color(0xFFFF9933);
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);
  static const Color brandSurface = Color(0xFFFBFBFD);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF34C759);
      case 'inprogress':
        return brandOrange;
      case 'accepted':
        return brandBlue;
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.amber.shade800;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'completed'.tr;
      case 'inprogress':
        return 'in_progress'.tr;
      case 'accepted':
        return 'accepted'.tr;
      case 'cancelled':
        return 'cancelled'.tr;
      case 'pending':
      default:
        return 'pending'.tr;
    }
  }

  String _getServiceTitle(String serviceType) {
    switch (serviceType.toLowerCase()) {
      case 'furniture':
        return 'Luxury Furniture Moving'.tr;
      case 'towing':
        return 'Car rescue and towing'.tr;
      case 'pestcontrol':
        return 'Pest control and disinfection'.tr;
      default:
        return serviceType;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brandSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: Colors.black.withOpacity(0.04),
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          "orders_record".tr,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: brandDarkText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F3F7),
                borderRadius: BorderRadius.circular(22),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2)),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: brandBlue,
                unselectedLabelColor: brandMuted,
                labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 14),
                unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600, fontSize: 14),
                onTap: (_) => HapticFeedback.selectionClick(),
                tabs: [
                  Tab(text: "completed_and_cancelled".tr),
                  Tab(text: "active_orders".tr),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: brandBlue));
        }

        return TabBarView(
          controller: _tabController,
          physics: const BouncingScrollPhysics(),
          children: [
            // History Tab (Completed / Cancelled)
            _buildOrdersList(controller.historyOrders, emptyMessage: "no_history_orders".tr),
            // Active Tab (Pending / Accepted / InProgress)
            _buildOrdersList(controller.activeOrders, emptyMessage: "no_current_orders".tr, isActiveTab: true),
          ],
        );
      }),
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orderList, {required String emptyMessage, bool isActiveTab = false}) {
    if (orderList.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => controller.fetchOrders(),
        color: brandBlue,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * 0.2),
            Center(
              child: Column(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 70, color: brandMuted.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  Text(
                    emptyMessage,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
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

    return RefreshIndicator(
      onRefresh: () => controller.fetchOrders(),
      color: brandBlue,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: orderList.length,
        itemBuilder: (context, index) {
          final order = orderList[index];
          final String status = (order['status'] ?? 'Pending').toString();
          final String id = order['id']?.toString() ?? '';
          final String price = (order['total'] ?? order['price'] ?? '0').toString();
          final String service = _getServiceTitle(order['serviceType']?.toString() ?? '');

          return _AnimatedProviderOrderCard(
            order: order,
            id: id,
            service: service,
            status: _getStatusText(status),
            statusColor: _getStatusColor(status),
            price: price,
            customerName: order['customer']?['name']?.toString() ?? '',
            customerPhone: order['customer']?['phoneNumber']?.toString() ?? '',
            rawStatus: status,
            onAction: (action) => controller.updateStatus(int.parse(id), action),
          );
        },
      ),
    );
  }
}

class _AnimatedProviderOrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final String id;
  final String service;
  final String status;
  final Color statusColor;
  final String price;
  final String customerName;
  final String customerPhone;
  final String rawStatus;
  final Function(String action)? onAction;

  const _AnimatedProviderOrderCard({
    required this.order,
    required this.id,
    required this.service,
    required this.status,
    required this.statusColor,
    required this.price,
    this.customerName = '',
    this.customerPhone = '',
    this.rawStatus = '',
    this.onAction,
  });

  @override
  State<_AnimatedProviderOrderCard> createState() => _AnimatedProviderOrderCardState();
}

class _AnimatedProviderOrderCardState extends State<_AnimatedProviderOrderCard> {
  bool _isPressed = false;
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandBlue = Color(0xFF0066CC);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: AnimatedScale(
        scale: _isPressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 150),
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
            border: Border.all(color: const Color(0xFFE5E5EA)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: () {
                HapticFeedback.lightImpact();
                Get.to(() => ProviderOrderDetailsScreen(order: widget.order));
              },
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header: Status Badge & Order Number
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: widget.statusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: widget.statusColor.withOpacity(0.25)),
                          ),
                          child: Text(
                            widget.status,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              color: widget.statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          "${"order_number".tr} #${widget.id}",
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w800,
                            color: brandDarkText,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: Color(0xFFF2F2F7)),
                    ),
                    // Price & Service Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.price,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w800,
                                color: brandDarkText,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "sar".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF86868B),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          widget.service,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Color(0xFF86868B),
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    if (widget.customerName.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.person_outline_rounded, size: 16, color: Color(0xFF86868B)),
                          const SizedBox(width: 6),
                          Text(
                            widget.customerName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF86868B),
                            ),
                          ),
                        ],
                      ),
                    ],

                    // Quick Map & Tracking Banner
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F5FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: brandBlue.withOpacity(0.15)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: brandBlue.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.map_rounded, color: brandBlue, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "view_order_details_track_map".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: brandBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: brandBlue, size: 12),
                        ],
                      ),
                    ),

                    // Direct Action Buttons based on Status
                    if (widget.rawStatus == 'Pending' && widget.onAction != null) ...[
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => widget.onAction!('accept'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandBlue,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: Text(
                                "accept_order".tr,
                                style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => widget.onAction!('reject'),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                "reject_order".tr,
                                style: const TextStyle(fontFamily: 'Cairo', color: Colors.red, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (widget.rawStatus == 'Accepted' && widget.onAction != null) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => widget.onAction!('start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9933),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          "start_order".tr,
                          style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ] else if (widget.rawStatus == 'InProgress' && widget.onAction != null) ...[
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => widget.onAction!('complete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF34C759),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          "complete_order".tr,
                          style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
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