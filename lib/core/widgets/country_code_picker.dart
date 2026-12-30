import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CountryCodeItem {
  final String nameAr;
  final String nameEn;
  final String dialCode;
  final String flag;

  const CountryCodeItem({
    required this.nameAr,
    required this.nameEn,
    required this.dialCode,
    required this.flag,
  });
}

const List<CountryCodeItem> kSupportedCountryCodes = [
  CountryCodeItem(nameAr: 'السعودية', nameEn: 'Saudi Arabia', dialCode: '+966', flag: '🇸🇦'),
  CountryCodeItem(nameAr: 'فلسطين / إسرائيل', nameEn: 'Palestine / Israel', dialCode: '+972', flag: '🇵🇸'),
  CountryCodeItem(nameAr: 'فلسطين', nameEn: 'Palestine', dialCode: '+970', flag: '🇵🇸'),
  CountryCodeItem(nameAr: 'مصر', nameEn: 'Egypt', dialCode: '+20', flag: '🇪🇬'),
  CountryCodeItem(nameAr: 'الإمارات', nameEn: 'UAE', dialCode: '+971', flag: '🇦🇪'),
  CountryCodeItem(nameAr: 'الكويت', nameEn: 'Kuwait', dialCode: '+965', flag: '🇰🇼'),
  CountryCodeItem(nameAr: 'قطر', nameEn: 'Qatar', dialCode: '+974', flag: '🇶🇦'),
  CountryCodeItem(nameAr: 'البحرين', nameEn: 'Bahrain', dialCode: '+973', flag: '🇧🇭'),
  CountryCodeItem(nameAr: 'عُمان', nameEn: 'Oman', dialCode: '+968', flag: '🇴🇲'),
  CountryCodeItem(nameAr: 'الأردن', nameEn: 'Jordan', dialCode: '+962', flag: '🇯🇴'),
  CountryCodeItem(nameAr: 'لبنان', nameEn: 'Lebanon', dialCode: '+961', flag: '🇱🇧'),
  CountryCodeItem(nameAr: 'العراق', nameEn: 'Iraq', dialCode: '+964', flag: '🇮🇶'),
  CountryCodeItem(nameAr: 'تركيا', nameEn: 'Turkey', dialCode: '+90', flag: '🇹🇷'),
  CountryCodeItem(nameAr: 'المملكة المتحدة', nameEn: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
  CountryCodeItem(nameAr: 'الولايات المتحدة', nameEn: 'United States', dialCode: '+1', flag: '🇺🇸'),
];

class CountryCodePicker extends StatelessWidget {
  final String selectedCode;
  final ValueChanged<String> onChanged;
  final Color surfaceColor;
  final Color textColor;

  const CountryCodePicker({
    super.key,
    required this.selectedCode,
    required this.onChanged,
    this.surfaceColor = const Color(0xFFFBFBFD),
    this.textColor = const Color(0xFF1D1D1F),
  });

  CountryCodeItem get _currentItem {
    return kSupportedCountryCodes.firstWhere(
      (c) => c.dialCode == selectedCode,
      orElse: () => kSupportedCountryCodes.first,
    );
  }

  void _openPicker(BuildContext context) {
    final isAr = Get.locale?.languageCode == 'ar';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = kSupportedCountryCodes.where((item) {
              final q = query.trim().toLowerCase();
              if (q.isEmpty) return true;
              return item.nameAr.contains(q) ||
                  item.nameEn.toLowerCase().contains(q) ||
                  item.dialCode.contains(q);
            }).toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
                ),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isAr ? 'اختر كود الدولة' : 'Select Country Code',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (v) => setModalState(() => query = v),
                        decoration: InputDecoration(
                          hintText: isAr ? 'ابحث باسم الدولة أو الكود...' : 'Search country or code...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: surfaceColor,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => Divider(color: Colors.grey.shade100, height: 1),
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            final isSelected = item.dialCode == selectedCode;
                            return ListTile(
                              onTap: () {
                                onChanged(item.dialCode);
                                Navigator.pop(ctx);
                              },
                              leading: Text(item.flag, style: const TextStyle(fontSize: 22)),
                              title: Text(
                                isAr ? item.nameAr : item.nameEn,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              trailing: Text(
                                item.dialCode,
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? const Color(0xFF0066CC) : Colors.grey.shade700,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = _currentItem;
    return InkWell(
      onTap: () => _openPicker(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: surfaceColor,
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 6),
            Text(
              item.dialCode,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w700,
                color: textColor.withOpacity(0.85),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: textColor.withOpacity(0.6),
            ),
          ],
        ),
      ),
    );
  }
}
