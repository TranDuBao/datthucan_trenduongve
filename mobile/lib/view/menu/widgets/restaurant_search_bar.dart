import 'package:flutter/material.dart';
import '../../../common/color_extension.dart';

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
          hintText: 'Tìm món ăn trong quán...',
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

