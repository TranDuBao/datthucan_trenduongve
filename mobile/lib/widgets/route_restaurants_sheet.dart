import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../common/format_utils.dart';
import '../providers/map_provider.dart';
import '../view/menu/restaurant_detail_view.dart';
import '../view/reservation/reservation_booking_view.dart';
import '../view/main_tabview/main_tabview.dart';
import '../common_widget/smart_network_image.dart';
import '../common/food_image_helper.dart';

int _safeInt(dynamic val, {int fallback = 0}) {
  if (val == null) return fallback;
  if (val is num) return val.toInt();
  final s = val.toString();
  return int.tryParse(s) ?? (double.tryParse(s)?.toInt() ?? fallback);
}

double? _safeDouble(dynamic val) {
  if (val == null) return null;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString());
}

class RouteRestaurantsSheet extends StatelessWidget {
  final MapProvider provider;

  const RouteRestaurantsSheet({super.key, required this.provider});

  static void show(BuildContext context, MapProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => RouteRestaurantsSheet(provider: provider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurants = provider.routeRestaurants;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFC6011).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.storefront_rounded, color: Color(0xFFFC6011), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.foodRouteOption == FoodRouteOption.dineIn
                            ? 'Quán nhận đặt bàn trên lộ trình (${restaurants.length})'
                            : context.l10n.routeRestaurantsTitle(restaurants.length),
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF0F172A),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        provider.foodRouteOption == FoodRouteOption.dineIn
                            ? 'Chọn quán để đặt bàn trước khi đến nơi'
                            : context.l10n.routeRestaurantsSubtitle,
                        style: GoogleFonts.outfit(
                          color: const Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFFE2E8F0), height: 1),
          Flexible(
            child: restaurants.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off_rounded, color: Color(0xFF94A3B8), size: 48),
                        const SizedBox(height: 12),
                        Text(
                          context.l10n.routeNoRestaurantsFound,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(color: const Color(0xFF64748B), fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFC6011),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            final mainTab = context.findAncestorStateOfType<MainTabViewState>();
                            if (mainTab != null) mainTab.changeTab(1);
                          },
                          child: Text(
                            context.l10n.routeExploreFullMenu,
                            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    itemCount: restaurants.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) {
                      final r = restaurants[idx] as Map;
                      final storeName = (r['tenQuan'] ?? r['name'] ?? ctx.l10n.restaurantDefaultName).toString();
                      final address = (r['diaChi'] ?? r['address'] ?? ctx.l10n.pickupAddressDefault).toString();
                      final int dist = _safeInt(r['distanceFromRouteMeters']);
                      final int prepTime = _safeInt(r['thoiGianChuanBi'], fallback: 15);
                      final double rating = _safeDouble(r['diemDanhGiaTB']) ??
                          _safeDouble(r['danhGiaTrungBinh']) ??
                          _safeDouble(r['rate']) ??
                          0.0;
                      final int ratingCount = _safeInt(r['soLuongDanhGia'] ?? r['soLuotDanhGia'] ?? r['ratingCount']);
                      final bool hasRealRating = rating > 0 && ratingCount > 0 && r['chuaCoDanhGia'] != true;
                      final double? storeLat = _safeDouble(r['lat']) ?? _safeDouble(r['latitude']);
                      final double? storeLng = _safeDouble(r['lng']) ?? _safeDouble(r['longitude']);
                      final userLat = provider.originPlace?.latLng.latitude;
                      final userLng = provider.originPlace?.latLng.longitude;

                      String distanceText = '';
                      if (userLat != null && userLng != null && storeLat != null && storeLng != null) {
                        final double dMeters = Geolocator.distanceBetween(userLat, userLng, storeLat, storeLng);
                        if (dMeters >= 1000) {
                          distanceText = '${(dMeters / 1000).toStringAsFixed(1)} km';
                        } else {
                          distanceText = '${dMeters.round()} m';
                        }
                      }

                      final bool isDineIn = provider.foodRouteOption == FoodRouteOption.dineIn;
                      void handleViewRoute() {
                        Navigator.pop(ctx);
                        provider.selectStopoverRestaurant(Map<String, dynamic>.from(r));
                      }

                      void handleRestaurantAction() {
                        Navigator.pop(ctx);
                        if (isDineIn) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReservationBookingView(restaurantObj: r),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RestaurantDetailView(restaurantObj: r),
                            ),
                          );
                        }
                      }

                      return InkWell(
                        onTap: handleRestaurantAction,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Thumbnail with Rating Badge
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    SmartNetworkImage(
                                      imageUrl: FoodImageHelper.getRestaurantImage(
                                        r['img'] ?? r['image'] ?? r['hinhAnh'],
                                        r['tenQuan'] ?? r['name'] ?? '',
                                        id: _safeInt(r['maQuan'] ?? r['id']),
                                        category: r['danhMuc']?.toString(),
                                      ),
                                      width: 76,
                                      height: 76,
                                      borderRadius: BorderRadius.circular(12),
                                      placeholderIcon: Icons.restaurant_rounded,
                                    ),
                                    Positioned(
                                      bottom: 4,
                                      right: 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(6),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.15),
                                              blurRadius: 3,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: hasRealRating
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 12),
                                                  const SizedBox(width: 2),
                                                  Text(
                                                    rating.toStringAsFixed(1),
                                                    style: GoogleFonts.outfit(
                                                      color: const Color(0xFF0F172A),
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Text(
                                                ctx.l10n.badgeNew,
                                                style: GoogleFonts.outfit(
                                                  color: const Color(0xFFFC6011),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                // Store Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        storeName,
                                        style: GoogleFonts.outfit(
                                          color: const Color(0xFF0F172A),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        address,
                                        style: GoogleFonts.outfit(
                                          color: const Color(0xFF64748B),
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Builder(
                                            builder: (_) {
                                              final bool isVeryConvenient = dist <= 150;
                                              final bool isConvenient = dist <= 400;
                                              final Color bgColor = isVeryConvenient
                                                  ? const Color(0xFFECFDF5)
                                                  : (isConvenient ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB));
                                              final Color borderColor = isVeryConvenient
                                                  ? const Color(0xFFA7F3D0)
                                                  : (isConvenient ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A));
                                              final Color textColor = isVeryConvenient
                                                  ? const Color(0xFF059669)
                                                  : (isConvenient ? const Color(0xFF15803D) : const Color(0xFFD97706));
                                              final String label = dist <= 0
                                                  ? 'Rất tiện • ${ctx.l10n.routeOnRoute}'
                                                  : isVeryConvenient
                                                      ? 'Rất tiện • ${ctx.l10n.routeDetourMeters(dist)}'
                                                      : isConvenient
                                                          ? 'Tiện đường • ${ctx.l10n.routeDetourMeters(dist)}'
                                                          : ctx.l10n.routeDetourMeters(dist);
                                              return Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: bgColor,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: borderColor),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.north_east_rounded, size: 11, color: textColor),
                                                    const SizedBox(width: 3),
                                                    Text(
                                                      label,
                                                      style: GoogleFonts.outfit(
                                                        color: textColor,
                                                        fontSize: 10,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.timer_outlined, size: 12, color: Color(0xFF64748B)),
                                              const SizedBox(width: 3),
                                              Text(
                                                ctx.l10n.routePrepTimeApprox(prepTime),
                                                style: GoogleFonts.outfit(
                                                  color: const Color(0xFF64748B),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Bottom Row: Distance + Action Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        ctx.l10n.routeDistanceLabel,
                                        style: GoogleFonts.outfit(
                                          color: const Color(0xFF64748B),
                                          fontSize: 12,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          distanceText.isNotEmpty ? distanceText : '1.2 km',
                                          style: GoogleFonts.outfit(
                                            color: const Color(0xFF0F172A),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: handleViewRoute,
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF7ED),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: const Color(0xFFFDBA74)),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.alt_route_rounded,
                                              color: Color(0xFFEA580C),
                                              size: 13,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Xem đường',
                                              style: GoogleFonts.outfit(
                                                color: const Color(0xFFEA580C),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: handleRestaurantAction,
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFC6011),
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFC6011).withValues(alpha: 0.25),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isDineIn ? Icons.table_restaurant_rounded : Icons.restaurant_menu_rounded,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isDineIn ? 'Đặt bàn' : ctx.l10n.routeViewMenu,
                                              style: GoogleFonts.outfit(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 15),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
