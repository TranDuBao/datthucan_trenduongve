import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common/color_extension.dart';
import '../../../common/format_utils.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/map_provider.dart';
import '../../more/my_order_view.dart';

class RestaurantStickyCartBar extends StatelessWidget {
  final Map restaurantObj;
  final bool isDark;

  const RestaurantStickyCartBar({
    super.key,
    required this.restaurantObj,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.items.isEmpty) return const SizedBox.shrink();

    return Positioned(
      left: 16,
      right: 16,
      bottom: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E232E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.storeFloatingCartTotal(cart.items.length),
                  style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 11),
                ),
                Text(
                  FormatUtils.formatCurrency(cart.total, locale: Localizations.localeOf(context)),
                  style: TextStyle(
                    color: TColor.primaryTextOf(context),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () {
                try {
                  context.read<MapProvider>().selectStopoverRestaurant(
                        Map<String, dynamic>.from(restaurantObj),
                      );
                } catch (_) {}
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyOrderView()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: TColor.primary,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18),
              label: Text(
                context.l10n.storeFloatingOrderNow,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
