import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class WithdrawalBottomSheet extends StatefulWidget {
  final dynamic controller;

  const WithdrawalBottomSheet({super.key, required this.controller});

  static Future<void> show(BuildContext context, dynamic controller) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WithdrawalBottomSheet(controller: controller),
    );
  }

  @override
  State<WithdrawalBottomSheet> createState() => _WithdrawalBottomSheetState();
}

class _WithdrawalBottomSheetState extends State<WithdrawalBottomSheet> {
  static const Color brandBlue = Color(0xFF0066CC);
  static const Color brandDarkBlue = Color(0xFF004C99);
  static const Color brandDarkText = Color(0xFF1D1D1F);
  static const Color brandMuted = Color(0xFF86868B);

  String? _selectedPercentage;

  void _applyPercentage(double fraction, String label) {
    HapticFeedback.lightImpact();
    setState(() => _selectedPercentage = label);
    final total = widget.controller.availableBalance.value;
    final amount = (total * fraction).clamp(0.0, total);
    widget.controller.amountController.text = amount > 0 ? amount.toStringAsFixed(2) : "0.00";
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final balance = widget.controller.availableBalance.value;

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 25,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E5EA),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),

              // Header Row
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: brandBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.account_balance_rounded, color: brandBlue, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "withdraw_request_title".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: brandDarkText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "transfer_balance_desc".tr,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: brandMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF2F3F7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: brandMuted),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Available Balance Gradient Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [brandBlue, brandDarkBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: brandBlue.withOpacity(0.3),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "withdrawable_balance".tr,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "available_for_withdrawal".tr,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          balance.toStringAsFixed(2),
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            "currency".tr,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Quick Percentage Fill Chips
                    Row(
                      children: [
                        _buildQuickChip(0.25, "25%"),
                        const SizedBox(width: 8),
                        _buildQuickChip(0.50, "50%"),
                        const SizedBox(width: 8),
                        _buildQuickChip(0.75, "75%"),
                        const SizedBox(width: 8),
                        _buildQuickChip(1.0, "withdraw_all".tr),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Amount Input Field
              _buildInputLabel("amount_label".tr, Icons.payments_outlined),
              TextField(
                controller: widget.controller.amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: brandDarkText,
                ),
                onChanged: (_) {
                  if (_selectedPercentage != null) {
                    setState(() => _selectedPercentage = null);
                  }
                },
                decoration: InputDecoration(
                  hintText: "0.00",
                  hintStyle: const TextStyle(fontFamily: 'Cairo', color: Color(0xFFC7C7CC)),
                  prefixIcon: const Icon(Icons.attach_money_rounded, color: brandBlue, size: 22),
                  suffixIcon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    child: Text(
                      "currency".tr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w700,
                        color: brandMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: brandBlue, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // IBAN Input Field
              _buildInputLabel("iban_label".tr, Icons.account_balance_rounded),
              TextField(
                controller: widget.controller.ibanController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: brandDarkText,
                  letterSpacing: 1.0,
                ),
                decoration: InputDecoration(
                  hintText: "SA00 0000 0000 0000 0000 0000",
                  hintStyle: const TextStyle(
                    fontFamily: 'Cairo',
                    color: Color(0xFFC7C7CC),
                    letterSpacing: 0,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.credit_card_rounded, color: brandMuted, size: 22),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: brandBlue, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Security & Timeline Notice
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: brandBlue.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded, color: brandBlue, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "secure_bank_notice".tr,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF336699),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // Submit Button
              Obx(() => Container(
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [brandBlue, brandDarkBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: brandBlue.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: widget.controller.isSubmitting.value
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              widget.controller.submitWithdrawal();
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: widget.controller.isSubmitting.value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              "send_request".tr,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickChip(double fraction, String label) {
    final bool isSelected = _selectedPercentage == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => _applyPercentage(fraction, label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? brandBlue : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2, right: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: brandMuted),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: brandDarkText,
            ),
          ),
        ],
      ),
    );
  }
}
