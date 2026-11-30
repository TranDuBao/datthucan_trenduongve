import 'package:flutter/material.dart';
import '../../../common/color_extension.dart';
import '../../../common/food_translate_helper.dart';

String normalizeDishSearchText(String input) {
  var s = input.toLowerCase().trim();
  const viet = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
  const ascii = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  for (var i = 0; i < viet.length; i++) {
    s = s.replaceAll(viet[i], ascii[i]);
  }
  return s;
}

bool matchesDishQuery(dynamic item, String rawQuery) {
  final q = normalizeDishSearchText(rawQuery);
  if (q.isEmpty) return true;
  if (item is! Map) return false;

  final viName = (item['name'] ?? item['tenMonAn'] ?? '').toString();
  final enName = (item['nameEn'] ?? item['tenMonAnEn'] ?? '').toString();
  final autoEnName = FoodTranslateHelper.translate(viName);
  final desc = (item['description'] ?? item['moTa'] ?? '').toString();

  return normalizeDishSearchText(viName).contains(q) ||
      normalizeDishSearchText(enName).contains(q) ||
      normalizeDishSearchText(autoEnName).contains(q) ||
      normalizeDishSearchText(desc).contains(q);
}

class RestaurantSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  const RestaurantSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.query,
    required this.onChanged,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: TColor.cardOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TColor.primary.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: TColor.primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 14),
        decoration: InputDecoration(
          hintText: Localizations.localeOf(context).languageCode == 'en'
              ? 'Search dishes in store...'
              : 'Tìm món ăn trong quán...',
          hintStyle: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13.5),
          prefixIcon: Icon(Icons.search_rounded, color: TColor.primary, size: 20),
          suffixIcon: IconButton(
            icon: Icon(
              query.isNotEmpty ? Icons.clear_rounded : Icons.close_rounded,
              color: TColor.secondaryTextOf(context),
              size: 18,
            ),
            onPressed: () {
              if (query.isNotEmpty) {
                controller.clear();
                onChanged('');
              } else {
                onClose();
              }
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }
}

