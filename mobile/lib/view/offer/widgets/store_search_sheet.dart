import 'package:flutter/material.dart';

import '../../../common/color_extension.dart';
import '../../../common/food_translate_helper.dart';
import '../../../common/format_utils.dart';
import '../../../common_widget/smart_network_image.dart';
import '../../menu/item_details_view.dart';
import '../../menu/restaurant_detail_view.dart';
import '../../menu/widgets/restaurant_search_bar.dart';

/// Modal bottom sheet allowing users to search both restaurants and dishes
/// with live suggestions sorted by rating and sales volume.
class StoreSearchSheet extends StatefulWidget {
  final List<dynamic> stores;

  const StoreSearchSheet({super.key, required this.stores});

  @override
  State<StoreSearchSheet> createState() => _StoreSearchSheetState();
}

class _StoreSearchSheetState extends State<StoreSearchSheet> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _isClosed(Map store) {
    final raw = (store['trangThai'] ?? 'mở cửa').toString().toLowerCase().trim();
    return raw == 'đóng cửa' || raw == 'ngưng kinh doanh' || raw == 'closed';
  }

  int _asInt(dynamic v) => int.tryParse((v ?? 0).toString()) ?? 0;
  double _asDouble(dynamic v) => double.tryParse((v ?? 0).toString()) ?? 0.0;

  bool _matchesStore(Map store, String normalizedQuery) {
    if (normalizedQuery.isEmpty) return true;
    final name = normalizeDishSearchText((store['name'] ?? '').toString());
    final address = normalizeDishSearchText((store['address'] ?? '').toString());
    final type = normalizeDishSearchText((store['type'] ?? '').toString());
    return name.contains(normalizedQuery) ||
        address.contains(normalizedQuery) ||
        type.contains(normalizedQuery);
  }

  List<Map<String, dynamic>> _collectMatchingDishes(String rawQuery) {
    final List<Map<String, dynamic>> dishes = [];
    for (final rawStore in widget.stores) {
      if (rawStore is! Map) continue;
      final items = (rawStore['all_items'] as List?) ??
          (rawStore['featured_items'] as List?) ??
          const [];
      for (final rawItem in items) {
        if (rawItem is! Map) continue;
        if (rawQuery.trim().isEmpty || matchesDishQuery(rawItem, rawQuery)) {
          final dish = Map<String, dynamic>.from(rawItem);
          dish['_storeRef'] = rawStore;
          dish['tenQuan'] ??= rawStore['name'];
          dish['restaurantName'] ??= rawStore['name'];
          dish['maQuan'] ??= rawStore['maQuan'] ?? rawStore['id'];
          dishes.add(dish);
        }
      }
    }

    dishes.sort((a, b) {
      final rCmp = _asDouble(b['rating'] ?? b['diemDanhGiaTB'])
          .compareTo(_asDouble(a['rating'] ?? a['diemDanhGiaTB']));
      if (rCmp != 0) return rCmp;
      final sCmp = _asInt(b['soLuongDaBan'] ?? b['soldCount'])
          .compareTo(_asInt(a['soLuongDaBan'] ?? a['soldCount']));
      if (sCmp != 0) return sCmp;
      return _asInt(b['ratingCount']).compareTo(_asInt(a['ratingCount']));
    });
    return dishes;
  }

  String _localizedDishName(BuildContext context, Map dish) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final rawName = (dish['name'] ?? dish['tenMonAn'] ?? '').toString();
    if (!isEn) return rawName;
    final enName = (dish['nameEn'] ?? dish['tenMonAnEn'] ?? '').toString().trim();
    if (enName.isNotEmpty) return enName;
    return FoodTranslateHelper.translate(rawName);
  }

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final normQuery = normalizeDishSearchText(_query);

    final matchingDishes = _collectMatchingDishes(_query);

    // Match stores directly by name/address/type, or if they serve a matching dish.
    final List<Map> matchingStores = [];
    final Set<dynamic> addedStoreIds = {};
    for (final rawStore in widget.stores) {
      if (rawStore is! Map) continue;
      final id = rawStore['maQuan'] ?? rawStore['id'] ?? rawStore['name'];
      if (_matchesStore(rawStore, normQuery)) {
        matchingStores.add(rawStore);
        addedStoreIds.add(id);
      }
    }
    if (normQuery.isNotEmpty) {
      for (final dish in matchingDishes) {
        final store = dish['_storeRef'];
        if (store is! Map) continue;
        final id = store['maQuan'] ?? store['id'] ?? store['name'];
        if (!addedStoreIds.contains(id)) {
          matchingStores.add(store);
          addedStoreIds.add(id);
        }
      }
    }

    final displayStores =
        normQuery.isEmpty ? matchingStores.take(4).toList() : matchingStores;
    final displayDishes =
        normQuery.isEmpty ? matchingDishes.take(8).toList() : matchingDishes;

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: TColor.bgOf(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: TColor.borderOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1B1E28)
                              : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: TColor.borderOf(context)),
                        ),
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          onChanged: (val) => setState(() => _query = val),
                          style: TextStyle(
                            color: TColor.primaryTextOf(context),
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: TColor.primary,
                              size: 20,
                            ),
                            hintText: isEn
                                ? 'Search stores or dishes...'
                                : 'Tìm quán ăn hoặc món ăn...',
                            hintStyle: TextStyle(
                              color: TColor.secondaryTextOf(context),
                              fontSize: 13.5,
                            ),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _controller.clear();
                                      setState(() => _query = '');
                                    },
                                    icon: Icon(
                                      Icons.close_rounded,
                                      color: TColor.secondaryTextOf(context),
                                      size: 18,
                                    ),
                                  )
                                : null,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        isEn ? 'Close' : 'Đóng',
                        style: TextStyle(
                          color: TColor.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: (displayStores.isEmpty && displayDishes.isEmpty)
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 46,
                                color: TColor.secondaryTextOf(context)
                                    .withValues(alpha: 0.45),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                isEn
                                    ? 'No matching stores or dishes found'
                                    : 'Không tìm thấy quán ăn hoặc món ăn phù hợp',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: TColor.secondaryTextOf(context),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          if (displayStores.isNotEmpty) ...[
                            _SectionTitle(
                              title: normQuery.isEmpty
                                  ? (isEn
                                      ? 'Top Rated & Popular Stores'
                                      : 'Quán nổi bật & bán chạy')
                                  : (isEn
                                      ? 'Suggested Stores (${matchingStores.length})'
                                      : 'Quán ăn gợi ý (${matchingStores.length})'),
                            ),
                            const SizedBox(height: 8),
                            ...displayStores.map((store) => _buildStoreTile(
                                  context,
                                  store,
                                  isEn: isEn,
                                )),
                            const SizedBox(height: 14),
                          ],
                          if (displayDishes.isNotEmpty) ...[
                            _SectionTitle(
                              title: normQuery.isEmpty
                                  ? (isEn ? 'Popular Dishes' : 'Món ăn gợi ý')
                                  : (isEn
                                      ? 'Suggested Dishes (${matchingDishes.length})'
                                      : 'Món ăn gợi ý (${matchingDishes.length})'),
                            ),
                            const SizedBox(height: 8),
                            ...displayDishes.map((dish) => _buildDishTile(
                                  context,
                                  dish,
                                  isEn: isEn,
                                )),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStoreTile(BuildContext context, Map store, {required bool isEn}) {
    final closed = _isClosed(store);
    final sold = _asInt(store['totalSold'] ?? store['soLuongDaBan']);
    final rate = (store['rate'] ?? '0.0').toString();
    final ratingCount = _asInt(store['ratingCount'] ?? store['rating']);
    final timeText = (store['time'] ?? '').toString();
    final localizedTime =
        isEn ? timeText.replaceAll('phút', 'mins') : timeText;

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantDetailView(restaurantObj: store),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: TColor.borderOf(context)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SmartNetworkImage(
                imageUrl: (store['image'] ?? '').toString(),
                width: 54,
                height: 54,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (store['name'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TColor.primaryTextOf(context),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (closed
                                  ? const Color(0xFFFF5252)
                                  : const Color(0xFF00C853))
                              .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          closed
                              ? (isEn ? 'Closed' : 'Đóng cửa')
                              : (isEn ? 'Open' : 'Đang mở'),
                          style: TextStyle(
                            color: closed
                                ? const Color(0xFFFF5252)
                                : const Color(0xFF00C853),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFFFB300), size: 15),
                      const SizedBox(width: 3),
                      Text(
                        '$rate ($ratingCount)',
                        style: TextStyle(
                          color: TColor.primaryTextOf(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (sold > 0) ...[
                        Text(
                          isEn ? ' • $sold sold' : ' • Đã bán $sold',
                          style: TextStyle(
                            color: TColor.secondaryTextOf(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (localizedTime.isNotEmpty) ...[
                        Expanded(
                          child: Text(
                            ' • $localizedTime',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: TColor.secondaryTextOf(context),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: TColor.secondaryTextOf(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDishTile(
    BuildContext context,
    Map<String, dynamic> dish, {
    required bool isEn,
  }) {
    final sold = _asInt(dish['soLuongDaBan'] ?? dish['soldCount']);
    final rating = _asDouble(dish['rating'] ?? dish['diemDanhGiaTB']);
    final priceText = FormatUtils.formatCurrency(
      dish['price'],
      locale: Localizations.localeOf(context),
    );
    final storeName = (dish['tenQuan'] ?? dish['restaurantName'] ?? '').toString();

    return InkWell(
      onTap: () {
        final itemPayload = Map<String, dynamic>.from(dish)..remove('_storeRef');
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemDetailsView(itemObj: itemPayload),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: TColor.borderOf(context)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SmartNetworkImage(
                imageUrl: (dish['image'] ?? '').toString(),
                width: 54,
                height: 54,
                fit: BoxFit.cover,
                placeholderIcon: Icons.fastfood,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _localizedDishName(context, dish),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: TColor.primaryTextOf(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: TColor.secondaryTextOf(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        priceText,
                        style: TextStyle(
                          color: TColor.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (rating > 0) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFFFB300), size: 14),
                        const SizedBox(width: 2),
                        Text(
                          rating.toStringAsFixed(1),
                          style: TextStyle(
                            color: TColor.secondaryTextOf(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (sold > 0) ...[
                        Text(
                          isEn ? ' • $sold sold' : ' • Đã bán $sold',
                          style: TextStyle(
                            color: TColor.secondaryTextOf(context),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: TColor.secondaryTextOf(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        color: TColor.primaryTextOf(context),
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
    );
  }
}

