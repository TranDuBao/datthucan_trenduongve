import 'package:flutter/material.dart';
import '../../../common/color_extension.dart';

class DishInfoBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const DishInfoBadge({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2E3B) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: TColor.secondaryTextOf(context)),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: TColor.primaryTextOf(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

