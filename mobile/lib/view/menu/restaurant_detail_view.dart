import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../common/color_extension.dart';
import '../../common/food_translate_helper.dart';
import '../../providers/cart_provider.dart';
import '../../providers/chat_provider.dart';
import '../../services/category_service.dart';
import '../../services/order_service.dart';
import '../../services/voucher_service.dart';
import '../../services/review_service.dart';
import '../../widgets/custom_toast.dart';
import '../../widgets/skeleton/food_item_skeleton.dart';
import '../more/restaurant_reviews_sheet.dart';
import '../../common_widget/smart_network_image.dart';
import '../../common/locator.dart';
import '../../common/format_utils.dart';
import '../../common/food_image_helper.dart';
import '../../services/socket_service.dart';
import 'item_details_view.dart';
import '../reservation/reservation_booking_view.dart';
import '../chat/store_chat_view.dart';
import 'widgets/restaurant_voucher_section.dart';
import 'widgets/restaurant_sticky_cart_bar.dart';
import 'widgets/restaurant_search_bar.dart';
import 'widgets/restaurant_sliver_app_bar.dart';

import '../../widgets/single_restaurant_warning_modal.dart';
import '../../widgets/guest_login_dialog.dart';

class RestaurantDetailView extends StatefulWidget {
  final Map restaurantObj;
  const RestaurantDetailView({super.key, required this.restaurantObj});

  @override
  State<RestaurantDetailView> createState() => _RestaurantDetailViewState();
}

class _RestaurantDetailViewState extends State<RestaurantDetailView> {
  bool isLoading = true;
  List<dynamic> categoriesWithItems = [];
  int selectedCategoryIndex = 0;
  bool isFav = false;
  bool _showSearchBar = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  double currentRate = 0.0;
  int currentRatingCount = 0;

  List<VoucherModel> storeVouchers = [];
  bool isLoadingVouchers = true;
  Set<int> collectedVoucherIds = {};
  late void Function(dynamic) _voucherListener;

  String _getCategoryDisplayName(BuildContext context, dynamic cat) {
    if (cat == null) return '';
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final name = (cat['name'] ?? cat['tenDanhMuc'] ?? '').toString().trim();
    final nameEn = (cat['nameEn'] ?? cat['tenDanhMucEn'])?.toString().trim();
    final lower = name.toLowerCase();

    if (lower == 'tất cả' || lower == 'all' || (cat['id'] == 0 && (lower.isEmpty || lower == 'tất cả' || lower == 'all'))) {
      return context.l10n.storeTabAll;
    }
    if (lower == 'thực đơn' || lower == 'menu') {
      return context.l10n.storeTabMenu;
    }
    if (isEn) {
      if (nameEn != null && nameEn.isNotEmpty && nameEn.toLowerCase() != 'thực đơn') {
        return nameEn;
      }
      const fallbacks = {
        'kem': 'Ice Cream',
        'bánh sinh nhật': 'Birthday Cake',
        'bánh ngọt': 'Pastries & Cakes',
        'cà phê': 'Coffee',
        'trà sữa': 'Milk Tea',
        'bún bò': 'Beef Noodles',
        'bún bò huế': 'Hue Beef Noodles',
        'cơm tấm': 'Broken Rice',
        'cơm': 'Rice Dishes',
        'phở': 'Pho Noodles',
        'phở truyền thống': 'Traditional Pho',
        'nước uống': 'Drinks',
        'nước uống & tráng miệng': 'Drinks & Desserts',
        'món ăn kèm': 'Side Dishes',
        'khai vị': 'Appetizers',
      };
      if (fallbacks.containsKey(lower)) {
        return fallbacks[lower]!;
      }
    }
    return name;
  }

  @override
  void initState() {
    super.initState();
    final rawRate = widget.restaurantObj["danhGiaTrungBinh"] ??
        widget.restaurantObj["danhgiatrungbinh"] ??
        widget.restaurantObj["diemDanhGiaTB"] ??
        widget.restaurantObj["rate"] ??
        widget.restaurantObj["ratingAvg"];
    final rawCount = widget.restaurantObj["soLuongDanhGia"] ??
        widget.restaurantObj["soluongdanhgia"] ??
        widget.restaurantObj["soLuotDanhGia"] ??
        widget.restaurantObj["ratingCount"] ??
        widget.restaurantObj["rating"] ??
        0;
    currentRatingCount = int.tryParse(rawCount.toString()) ?? 0;
    currentRate = double.tryParse((rawRate ?? 0).toString()) ?? 0.0;

    final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 1;
    final int resId = resIdRaw is int ? resIdRaw : (int.tryParse(resIdRaw.toString()) ?? 1);
    locator<SocketService>().joinRestaurantRoom(resId);
    locator<SocketService>().listenToMenuUpdates(_onMenuUpdated);

    _loadMenuData();
    _voucherListener = (_) {
      if (mounted) {
        VoucherService.fetchVouchers(maQuan: resId).then((vouchers) {
          if (mounted) setState(() => storeVouchers = vouchers);
        });
      }
    };
    locator<SocketService>().listenToVoucherUpdates(_voucherListener);
  }

  void _onMenuUpdated(dynamic data) {
    if (!mounted) return;
    try {
      final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 1;
      final int resId = resIdRaw is int ? resIdRaw : (int.tryParse(resIdRaw.toString()) ?? 1);
      final int? updatedStoreId = int.tryParse(data?['maQuan']?.toString() ?? '');
      if (updatedStoreId == null || updatedStoreId == resId) {
        _loadMenuData();
      }
    } catch (e) {
      debugPrint('[RestaurantDetail] _onMenuUpdated error: $e');
    }
  }

  @override
  void dispose() {
    final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 1;
    final int resId = resIdRaw is int ? resIdRaw : (int.tryParse(resIdRaw.toString()) ?? 1);
    locator<SocketService>().leaveRestaurantRoom(resId);
    locator<SocketService>().offMenuUpdates(_onMenuUpdated);
    locator<SocketService>().offVoucherUpdates(_voucherListener);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  String _formatVND(dynamic amount) {
    final val = double.tryParse((amount ?? 0).toString()) ?? 0.0;
    return "${val.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}₫";
  }

  bool _isSoldOutItem(dynamic item) {
    if (item is! Map) return false;
    final int qty = int.tryParse((item['soLuongMon'] ?? item['quantity'] ?? item['soLuong'] ?? 0).toString()) ?? 0;
    final String status = (item['trangThaiMon'] ?? item['status'] ?? '').toString().toUpperCase();
    return qty <= 0 || status == 'HET_HANG' || status == 'HET_MON' || status == 'TAM_NGUNG';
  }

  void _sortMenuItems(List<dynamic> items) {
    items.sort((a, b) {
      final aMap = a is Map ? a : {};
      final bMap = b is Map ? b : {};
      final aSoldOut = _isSoldOutItem(aMap);
      final bSoldOut = _isSoldOutItem(bMap);

      if (aSoldOut != bSoldOut) {
        return aSoldOut ? 1 : -1;
      }
      final aSales = int.tryParse((aMap['soLuongDaBan'] ?? aMap['soLuotBan'] ?? aMap['luotBan'] ?? aMap['soldCount'] ?? 0).toString()) ?? 0;
      final bSales = int.tryParse((bMap['soLuongDaBan'] ?? bMap['soLuotBan'] ?? bMap['luotBan'] ?? bMap['soldCount'] ?? 0).toString()) ?? 0;
      if (bSales != aSales) {
        return bSales.compareTo(aSales);
      }
      final aRating = double.tryParse((aMap['diemDanhGiaTB'] ?? aMap['rating'] ?? 0.0).toString()) ?? 0.0;
      final bRating = double.tryParse((bMap['diemDanhGiaTB'] ?? bMap['rating'] ?? 0.0).toString()) ?? 0.0;
      return bRating.compareTo(aRating);
    });
  }

  Future<void> _loadMenuData() async {
    setState(() {
      isLoading = true;
      isLoadingVouchers = true;
    });
    final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 1;
    final int resId = resIdRaw is int ? resIdRaw : (int.tryParse(resIdRaw.toString()) ?? 1);
    final resName = widget.restaurantObj['tenQuan'] ?? widget.restaurantObj['name'] ?? 'Phở Bò Gia Truyền Hà Nội - Nguyễn Trãi';
    final resAddress = widget.restaurantObj['diaChi'] ?? widget.restaurantObj['address'] ?? '235 Nguyễn Trãi, Quận 1, TP.HCM';

    // Đăng ký meta của quán vào CartProvider (không xóa giỏ hàng)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().registerRestaurant(id: resId, name: resName, address: resAddress);
    });

    // Fetch actual vouchers for this store from DB
    VoucherService.fetchVouchers(maQuan: resId).then((vouchers) {
      if (mounted) {
        setState(() {
          storeVouchers = vouchers;
          isLoadingVouchers = false;
        });
      }
    });

    // Fetch live ratings & reviews count directly from DB
    ReviewService.fetchRestaurantReviews(resId, limit: 1).then((res) {
      if (mounted && res['success'] == true) {
        setState(() {
          currentRatingCount = int.tryParse((res['total'] ?? currentRatingCount).toString()) ?? currentRatingCount;
          currentRate = double.tryParse((res['averageRating'] ?? currentRate).toString()) ?? currentRate;
        });
      }
    });

    final data = await CategoryService.fetchRestaurantMenuFromDB(resId);

    // Sort items in each category
    for (var cat in data) {
      final items = cat['items'] ?? [];
      if (items is List) {
        _sortMenuItems(items);
      }
    }

    // Combine all food items into a "Tất cả" category tab
    List<dynamic> allItems = [];
    for (var cat in data) {
      final items = cat['items'] ?? [];
      for (var item in items) {
        if (!allItems.any((e) => (e['id'] ?? e['maMonAn']) == (item['id'] ?? item['maMonAn']))) {
          allItems.add(item);
        }
      }
    }
    _sortMenuItems(allItems);

    // Filter and sanitize categories from backend data
    final List<dynamic> realCategories = [];
    final Set<String> seenNames = {};

    for (var cat in data) {
      final rawId = cat['id'] ?? cat['maDanhMuc'];
      final rawName = (cat['name'] ?? cat['tenDanhMuc'] ?? '').toString().trim();
      final lowerName = rawName.toLowerCase();

      // Skip invalid / placeholder / fallback categories
      if (rawId == 0 ||
          lowerName.isEmpty ||
          lowerName == 'thực đơn' ||
          lowerName == 'menu' ||
          lowerName == 'tất cả' ||
          lowerName == 'all') {
        continue;
      }

      final items = cat['items'];
      if (items is! List || items.isEmpty) {
        continue;
      }

      if (seenNames.contains(lowerName)) {
        continue;
      }
      seenNames.add(lowerName);

      realCategories.add(cat);
    }

    List<dynamic> fullCategories = [];
    if (realCategories.isEmpty) {
      if (allItems.isNotEmpty) {
        fullCategories.add({
          'id': 0,
          'name': 'Tất cả',
          'itemsCount': allItems.length,
          'items': allItems,
        });
      }
    } else if (realCategories.length == 1) {
      fullCategories.add({
        'id': realCategories.first['id'] ?? realCategories.first['maDanhMuc'] ?? 0,
        'name': realCategories.first['name'] ?? realCategories.first['tenDanhMuc'] ?? 'Tất cả',
        'nameEn': realCategories.first['nameEn'] ?? realCategories.first['tenDanhMucEn'],
        'itemsCount': (realCategories.first['items'] as List).length,
        'items': realCategories.first['items'],
      });
    } else {
      fullCategories.add({
        'id': 0,
        'name': 'Tất cả',
        'itemsCount': allItems.length,
        'items': allItems,
      });
      fullCategories.addAll(realCategories);
    }

    if (mounted) {
      setState(() {
        categoriesWithItems = fullCategories;
        selectedCategoryIndex = 0;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cart = context.watch<CartProvider>();

    final resName = widget.restaurantObj['tenQuan'] ?? widget.restaurantObj['name'] ?? 'Phở Bò Gia Truyền Hà Nội - Nguyễn Trãi';
    final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 1;
    final int resId = resIdRaw is int ? resIdRaw : (int.tryParse(resIdRaw.toString()) ?? 1);
    final resImg = FoodImageHelper.getRestaurantImage(
      widget.restaurantObj['img'] ?? widget.restaurantObj['image'],
      resName,
      id: resId,
      category: widget.restaurantObj['danhMuc'],
    );
    final resAddress = widget.restaurantObj['diaChi'] ?? widget.restaurantObj['address'] ?? '235 Nguyễn Trãi, Quận 1, TP.HCM';

    return Scaffold(
      backgroundColor: TColor.bgOf(context),
      body: RefreshIndicator(
        onRefresh: _loadMenuData,
        color: TColor.primary,
        child: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header Image & Action Bar
              RestaurantSliverAppBar(
                resImg: resImg,
                badgeText: (widget.restaurantObj['time'] ?? '').toString(),
                isFav: isFav,
                showSearchBar: _showSearchBar,
                onBack: () => Navigator.pop(context),
                onToggleSearch: () {
                  setState(() {
                    _showSearchBar = !_showSearchBar;
                    if (!_showSearchBar) {
                      _searchQuery = '';
                      _searchController.clear();
                    }
                  });
                  if (_showSearchBar) {
                    Future.delayed(const Duration(milliseconds: 80), () {
                      if (mounted) _searchFocusNode.requestFocus();
                    });
                  }
                },
                onToggleFav: () => setState(() => isFav = !isFav),
              ),

              // Restaurant Info & Offer Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              resName,
                              style: TextStyle(
                                color: TColor.primaryTextOf(context),
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Builder(builder: (context) {
                            final String storeStatus = (widget.restaurantObj['trangThai'] ?? widget.restaurantObj['trangthai'] ?? 'mở cửa').toString().toLowerCase().trim();
                            final bool isStoreClosed = storeStatus == 'đóng cửa' || storeStatus == 'ngưng kinh doanh' || storeStatus == 'closed';
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (isStoreClosed ? const Color(0xFFFF5252) : const Color(0xFF00E676)).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isStoreClosed ? "• ${context.l10n.storeStatusClosed}" : "• ${context.l10n.storeStatusOpen}",
                                style: TextStyle(
                                  color: isStoreClosed ? const Color(0xFFFF5252) : const Color(0xFF00E676),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (ctx) => RestaurantReviewsSheet(
                              restaurantId: resId,
                              restaurantName: resName,
                              averageRating: currentRatingCount > 0 ? currentRate : 0.0,
                              totalReviews: currentRatingCount,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              currentRatingCount > 0 && currentRate > 0
                                  ? "${currentRate.toStringAsFixed(1)} ($currentRatingCount)"
                                  : "0.0 (0)",
                              style: TextStyle(
                                color: TColor.primaryTextOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                " • $resAddress",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Nút Đặt bàn tại quán (Dine-in) + Nhắn tin
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  if (GuestLoginDialog.checkGuestAndPrompt(context, featureName: "đặt bàn")) {
                                    return;
                                  }
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReservationBookingView(
                                        restaurantObj: widget.restaurantObj,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.table_restaurant_rounded, color: Color(0xFF10B981), size: 18),
                                label: Text(
                                  context.l10n.storeDineInReservation,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.08),
                                  side: const BorderSide(color: Color(0xFF10B981), width: 1.2),
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  if (GuestLoginDialog.checkGuestAndPrompt(context, featureName: "nhắn tin với cửa hàng")) {
                                    return;
                                  }
                                  final resIdRaw = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? 0;
                                  final maQuan = resIdRaw is int ? resIdRaw : int.tryParse(resIdRaw.toString()) ?? 0;
                                  if (maQuan <= 0) return;

                                  final chatProvider = context.read<ChatProvider>();
                                  final conv = await chatProvider.openConversation(maQuan);
                                  if (!context.mounted) return;
                                  if (conv == null) {
                                    CustomToast.show(
                                      context,
                                      message: chatProvider.error ?? 'Không thể mở cuộc trò chuyện',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => StoreChatView(
                                        conversationId: conv.maCuocTroChuyen,
                                        maQuan: maQuan,
                                        title: resName,
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(Icons.chat_bubble_outline_rounded, color: TColor.primary, size: 17),
                                label: Text(
                                  Localizations.localeOf(context).languageCode == 'en' ? 'Chat' : 'Nhắn tin',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: TColor.primary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: TColor.primary.withValues(alpha: 0.08),
                                  side: BorderSide(color: TColor.primary, width: 1.2),
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Dynamic Horizontal Store Promo Voucher Box
                      RestaurantVoucherSection(
                        storeVouchers: storeVouchers,
                        collectedVoucherIds: collectedVoucherIds,
                        isLoadingVouchers: isLoadingVouchers,
                        formatVnd: _formatVND,
                        onVoucherCollected: (id) {
                          setState(() {
                            collectedVoucherIds.add(id);
                          });
                        },
                      ),
                      const SizedBox(height: 12),

                      if (_showSearchBar)
                        RestaurantSearchBar(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          query: _searchQuery,
                          onChanged: (val) => setState(() => _searchQuery = val.trim()),
                          onClose: () => setState(() {
                            _showSearchBar = false;
                            _searchQuery = '';
                            _searchController.clear();
                          }),
                        ),

                      // Category Tabs Scrollable Horizontal Bar (only show if multiple categories exist to filter)
                      if (categoriesWithItems.length > 1)
                        SizedBox(
                          height: 40,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: categoriesWithItems.length,
                            itemBuilder: (context, index) {
                              final cat = categoriesWithItems[index];
                              final isSelected = selectedCategoryIndex == index;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => selectedCategoryIndex = index);
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? TColor.primary : TColor.cardOf(context),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: isSelected ? TColor.primary : TColor.borderOf(context)),
                                  ),
                                  child: Text(
                                    _getCategoryDisplayName(context, cat),
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : TColor.primaryTextOf(context),
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    ),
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

              // Items Section List
              isLoading
                  ? const SliverToBoxAdapter(
                      child: FoodItemSkeletonList(itemCount: 5),
                    )
                  : categoriesWithItems.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Text(
                              context.l10n.storeEmptyItems,
                              style: TextStyle(color: TColor.secondaryTextOf(context)),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, catIdx) {
                              if (_searchQuery.isNotEmpty) {
                                // Khi tìm kiếm, chỉ hiển thị tab "Tất cả" (index 0) để tránh lặp món
                                if (catIdx != 0) return const SizedBox.shrink();
                              } else if (selectedCategoryIndex != catIdx &&
                                  selectedCategoryIndex < categoriesWithItems.length) {
                                // Filter to active selected category when not searching
                                return const SizedBox.shrink();
                              }

                              final cat = categoriesWithItems[catIdx];
                              final List rawItems = cat['items'] ?? [];
                              final List items = _searchQuery.isEmpty
                                  ? rawItems
                                  : rawItems.where((it) => matchesDishQuery(it, _searchQuery)).toList();
                              if (items.isEmpty) {
                                if (_searchQuery.isNotEmpty) {
                                  final isEn = Localizations.localeOf(context).languageCode == 'en';
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                                    child: Center(
                                      child: Text(
                                        isEn
                                            ? 'No dishes found matching "$_searchQuery"'
                                            : 'Không tìm thấy món nào khớp "$_searchQuery"',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 14),
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              }

                              return Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getCategoryDisplayName(context, cat),
                                      style: TextStyle(
                                        color: TColor.primaryTextOf(context),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ListView.builder(
                                      physics: const NeverScrollableScrollPhysics(),
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      itemCount: items.length,
                                      itemBuilder: (context, itemIdx) {
                                        final item = items[itemIdx];
                                        final price = double.tryParse((item['price'] ?? item['giaMonAn'] ?? 0).toString()) ?? 0.0;
                                        final dishName = (item['name'] ?? item['tenMonAn'] ?? '').toString();
final img = FoodImageHelper.getFoodImage(item['image'] ?? item['img'], dishName, id: item['id'] ?? item['maMonAn'] ?? 0);
                                        final int stockQty = int.tryParse((item['soLuongMon'] ?? item['quantity'] ?? item['soLuong'] ?? 0).toString()) ?? 0;
                                        final String status = (item['trangThaiMon'] ?? item['status'] ?? '').toString().toUpperCase();
                                        final bool isSoldOut = stockQty <= 0 || status == 'HET_HANG' || status == 'HET_MON' || status == 'TAM_NGUNG';

                                        final rawDishRate = item['rating'] ?? item['diemDanhGiaTB'] ?? item['danhGiaTrungBinh'] ?? 0;
                                        final rawDishRatingCount = item['ratingCount'] ?? item['soLuotDanhGia'] ?? item['soLuongDanhGia'] ?? 0;
                                        final double dishRate = double.tryParse(rawDishRate.toString()) ?? 0.0;
                                        final int dishRatingCount = int.tryParse(rawDishRatingCount.toString()) ?? 0;

                                        return GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => ItemDetailsView(
                                                itemObj: {
                                                  ...item,
                                                  'maQuan': resId,
                                                  'restaurantId': resId,
                                                  'tenQuan': widget.restaurantObj['tenQuan'] ?? widget.restaurantObj['name'] ?? item['tenQuan'],
                                                  'diaChi': widget.restaurantObj['diaChi'] ?? widget.restaurantObj['address'] ?? item['diaChi'],
                                                },
                                              ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            margin: const EdgeInsets.only(bottom: 14),
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: TColor.cardOf(context),
                                              borderRadius: BorderRadius.circular(16),
                                              border: Border.all(color: TColor.borderOf(context), width: 1),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.05),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Row(
                                              children: [
                                                // Food Image Thumbnail with Sold Out Overlay
                                                Stack(
                                                  children: [
                                                    Opacity(
                                                      opacity: isSoldOut ? 0.45 : 1.0,
                                                      child: SmartNetworkImage(
                                                        imageUrl: img,
                                                        width: 85,
                                                        height: 85,
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                    ),
                                                    if (isSoldOut)
                                                      Positioned.fill(
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            color: Colors.black.withOpacity(0.4),
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          alignment: Alignment.center,
                                                          child: Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                            decoration: BoxDecoration(
                                                              color: const Color(0xFFEF4444),
                                                              borderRadius: BorderRadius.circular(4),
                                                            ),
                                                            child: Text(
                                                              context.l10n.itemOutOfStockUpper,
                                                              style: const TextStyle(
                                                                color: Colors.white,
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w800,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(width: 12),

                                                // Info Column
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        (() {
                                                          final isEn = Localizations.localeOf(context).languageCode == 'en';
                                                          final enName = (item['nameEn'] ?? item['tenMonAnEn'])?.toString().trim();
                                                          final rawName = (item['name'] ?? item['tenMonAn'] ?? '').toString();
                                                          return (isEn && enName != null && enName.isNotEmpty)
                                                              ? enName
                                                              : (isEn ? FoodTranslateHelper.translate(rawName) : rawName);
                                                        })(),
                                                        style: TextStyle(
                                                          color: isSoldOut
                                                              ? TColor.secondaryTextOf(context)
                                                              : TColor.primaryTextOf(context),
                                                          fontSize: 15,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Row(
                                                        children: [
                                                          const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 14),
                                                          const SizedBox(width: 3),
                                                          Text(
                                                            dishRatingCount > 0 && dishRate > 0
                                                                ? "${dishRate.toStringAsFixed(1)}${dishRatingCount > 0 ? ' ($dishRatingCount)' : ''}"
                                                                : "0.0",
                                                            style: TextStyle(
                                                              color: dishRatingCount > 0 && dishRate > 0
                                                                  ? const Color(0xFFFF9800)
                                                                  : TColor.secondaryTextOf(context),
                                                              fontSize: 11,
                                                              fontWeight: FontWeight.w700,
                                                            ),
                                                          ),
                                                          const SizedBox(width: 5),
                                                          Text(
                                                            "•",
                                                            style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 10),
                                                          ),
                                                          const SizedBox(width: 5),
                                                          Expanded(
                                                            child: Text(
                                                              isSoldOut ? context.l10n.itemSuspended : context.l10n.itemFreshCooked,
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                              style: TextStyle(
                                                                color: TColor.secondaryTextOf(context),
                                                                fontSize: 11,
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Container(
                                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                            decoration: BoxDecoration(
                                                              color: isSoldOut
                                                                  ? const Color(0xFFFEE2E2)
                                                                  : const Color(0xFFECFDF5),
                                                              borderRadius: BorderRadius.circular(4),
                                                            ),
                                                            child: Text(
                                                              isSoldOut ? context.l10n.itemOutOfStock : context.l10n.itemStockPortions(stockQty),
                                                              style: TextStyle(
                                                                color: isSoldOut
                                                                    ? const Color(0xFFDC2626)
                                                                    : const Color(0xFF059669),
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w700,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Text(
                                                            "${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ",
                                                            style: TextStyle(
                                                              color: isSoldOut
                                                                  ? TColor.secondaryTextOf(context)
                                                                  : TColor.primaryTextOf(context),
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.w800,
                                                            ),
                                                          ),
                                                          // Add Button (+) or Sold Out tag
                                                          if (isSoldOut)
                                                            Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                                              decoration: BoxDecoration(
                                                                color: isDark
                                                                    ? const Color(0xFF2A2E3B)
                                                                    : const Color(0xFFE5E7EB),
                                                                borderRadius: BorderRadius.circular(12),
                                                              ),
                                                              child: Text(
                                                                context.l10n.itemOutOfStock,
                                                                style: TextStyle(
                                                                  color: TColor.secondaryTextOf(context),
                                                                  fontSize: 11,
                                                                  fontWeight: FontWeight.w700,
                                                                ),
                                                              ),
                                                            )
                                                          else
                                                            InkWell(
                                                              onTap: () {
                                                                final rawFId = item['id'] ?? item['maMonAn'];
                                                                final foodId = rawFId is int ? rawFId : (int.tryParse(rawFId?.toString() ?? '') ?? 1);
                                                                final foodName = (item['name'] ?? item['tenMonAn'] ?? 'Món').toString();
                                                                final rawResId = widget.restaurantObj['maQuan'] ?? widget.restaurantObj['id'] ?? widget.restaurantObj['restaurantId'];
                                                                final resId = rawResId is int ? rawResId : (int.tryParse(rawResId?.toString() ?? '') ?? 1);
                                                                final storeName = (widget.restaurantObj['tenQuan'] ?? widget.restaurantObj['name'] ?? 'Quán mới').toString();

                                                                void doAdd() {
                                                                  cart.addToCart(
                                                                    CartItemModel(
                                                                      foodId: foodId,
                                                                      foodName: foodName,
                                                                      price: price,
                                                                      quantity: 1,
                                                                      image: img,
                                                                      restaurantId: resId,
                                                                    ),
                                                                  );
                                                                  CustomToast.showSuccess(context, "Đã thêm $foodName vào giỏ hàng!");
                                                                }

                                                                if (cart.hasConflictWith(resId)) {
                                                                  final existingResName = cart.activeRestaurantName;
                                                                  SingleRestaurantWarningModal.show(
                                                                    context: context,
                                                                    existingRestaurantName: existingResName.isNotEmpty ? existingResName : 'Quán khác',
                                                                    newRestaurantName: storeName,
                                                                    onClearAndOrder: () {
                                                                      cart.clearCart();
                                                                      doAdd();
                                                                    },
                                                                  );
                                                                  return;
                                                                }

                                                                doAdd();
                                                              },
                                                              child: Container(
                                                                width: 32,
                                                                height: 32,
                                                                decoration: BoxDecoration(
                                                                  color: TColor.primary,
                                                                  shape: BoxShape.circle,
                                                                ),
                                                                child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                            childCount: categoriesWithItems.length,
                          ),
                        ),

              // Bottom Spacing for floating cart bar
              const SliverToBoxAdapter(child: SizedBox(height: 90)),
            ],
          ),

          // Sticky Bottom Floating Bar (Image 2 Bottom Bar)
          RestaurantStickyCartBar(
            restaurantObj: widget.restaurantObj,
            isDark: isDark,
          ),
        ],
      ),
    ),
    );
  }
}
