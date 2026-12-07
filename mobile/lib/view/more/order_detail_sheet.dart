import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../providers/map_provider.dart';
import '../../providers/chat_provider.dart';
import '../chat/store_chat_view.dart';
import '../../services/category_service.dart';
import '../../services/order_service.dart';
import '../../widgets/custom_toast.dart';
import '../../widgets/order_progress_stepper.dart';
import '../main_tabview/main_tabview.dart';
import '../../common_widget/smart_network_image.dart';
import '../../services/order_route_storage.dart';
import 'order_history_widgets.dart';
import '../../widgets/order_refund_status_card.dart';
import '../../widgets/order_refund_bank_sheet.dart';
import '../../widgets/contact_restaurant_dialog.dart';

/// Displays the full order detail as a bottom sheet.
/// [ordersList] is the live list so real-time updates are reflected.
/// [onCancelOrder] is called when the user taps "Hủy đơn" inside the sheet.
/// [onNavigateToItem] navigates to the food item details view.
void showOrderDetailSheet({
  required BuildContext context,
  required OrderServiceModel order,
  required List<OrderServiceModel> ordersList,
  required bool isDark,
  required void Function(StateSetter setState) setActiveSheetState,
  required VoidCallback clearActiveSheetState,
  required void Function(OrderServiceModel) onCancelOrder,
  required void Function(dynamic item, OrderServiceModel order) onNavigateToItem,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          setActiveSheetState(setSheetState);

          final currentOrder = ordersList.firstWhere(
            (o) => o.orderId == order.orderId,
            orElse: () => order,
          );

          final stepNum = OrderProgressStepper.getStepFromStatus(currentOrder.status);
          final formattedTotal = formatOrderTotal(currentOrder.totalAmount);
          final isCancelled = OrderProgressStepper.isCancelledStatus(currentOrder.status);

          final isEn = Localizations.localeOf(context).languageCode == 'en';
          String headerBadgeText = isEn ? 'Pending confirmation' : 'Chờ quán nhận';
          if (isCancelled) {
            headerBadgeText = isEn ? 'Cancelled' : 'Đã hủy đơn';
          } else {
            if (stepNum == 2) headerBadgeText = isEn ? 'Confirmed' : 'Quán đã nhận';
            if (stepNum == 3) headerBadgeText = isEn ? 'Preparing' : 'Đang làm món';
            if (stepNum == 4) headerBadgeText = isEn ? 'Ready for pickup' : 'Chờ ghé lấy';
            if (stepNum == 5) headerBadgeText = isEn ? 'Picked up' : 'Đã lấy hàng';
          }

          return _OrderDetailSheetContent(
            currentOrder: currentOrder,
            stepNum: stepNum,
            formattedTotal: formattedTotal,
            isCancelled: isCancelled,
            headerBadgeText: headerBadgeText,
            isDark: isDark,
            onCancelOrder: onCancelOrder,
            onNavigateToItem: onNavigateToItem,
            onEditBank: () async {
              final result = await OrderRefundBankSheet.show(
                context,
                orderId: currentOrder.orderId,
                refundId: currentOrder.refundId,
                initialBank: currentOrder.refundBank,
                initialAccountNumber: currentOrder.refundAccountNumber,
                initialAccountName: currentOrder.refundAccountName,
                refundAmount: currentOrder.refundAmount ?? currentOrder.totalAmount,
              );
              if (result != null) {
                currentOrder.refundBank = result['bankName'];
                currentOrder.refundAccountNumber = result['accountNumber'];
                currentOrder.refundAccountName = result['accountName'];
                setSheetState(() {});
              }
            },
            onStatusUpdated: () => setSheetState(() {}),
          );
        },
      );
    },
  ).whenComplete(clearActiveSheetState);
}

// ─────────────────────────────────────────────────────────────────────────────
// Private sheet content widget
// ─────────────────────────────────────────────────────────────────────────────
class _OrderDetailSheetContent extends StatelessWidget {
  final OrderServiceModel currentOrder;
  final int stepNum;
  final String formattedTotal;
  final bool isCancelled;
  final String headerBadgeText;
  final bool isDark;
  final void Function(OrderServiceModel) onCancelOrder;
  final void Function(dynamic item, OrderServiceModel order) onNavigateToItem;
  final VoidCallback onEditBank;
  final VoidCallback? onStatusUpdated;

  const _OrderDetailSheetContent({
    required this.currentOrder,
    required this.stepNum,
    required this.formattedTotal,
    required this.isCancelled,
    required this.headerBadgeText,
    required this.isDark,
    required this.onCancelOrder,
    required this.onNavigateToItem,
    required this.onEditBank,
    this.onStatusUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.82),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF12141C) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          // Handle bar
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF3B4052) : const Color(0xFFD0D4E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Title row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      isEn ? 'Order #DH${currentOrder.orderId}' : 'Chi tiết đơn #DH${currentOrder.orderId}',
                      style: TextStyle(
                        color: isDark ? Colors.white : const Color(0xFF101828),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9E6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE5A3)),
                      ),
                      child: Text(
                        '● $headerBadgeText',
                        style: const TextStyle(
                          color: Color(0xFFD97706),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E2230) : const Color(0xFFF3F4F6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 11,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFC6011),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${isEn ? 'Self-pickup along route • Placed at ' : 'Tự ghé lấy trên lộ trình về • Đặt lúc '}'
                    '${formatOrderPlacedAt(currentOrder.createdAt)}',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF707688) : const Color(0xFF667085),
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          const Divider(height: 1, color: Color(0xFFF2F4F7)),

          // Scrollable body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentOrder.pickupTime.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF231D1A) : const Color(0xFFFFF4EE),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFF4B3224) : const Color(0xFFFFE0CC),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFC6011).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.alarm_on_rounded,
                              color: Color(0xFFFC6011),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEn ? 'Scheduled pickup time' : 'Giờ hẹn lấy món',
                                  style: TextStyle(
                                    color: isDark ? const Color(0xFFB6BCCB) : const Color(0xFF667085),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  formatPickupDateTime(currentOrder.pickupTime),
                                  style: TextStyle(
                                    color: isDark ? Colors.white : const Color(0xFF101828),
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // 1. Progress tracker / Cancellation & Refund card
                  if (isCancelled)
                    OrderRefundStatusCard(
                      order: currentOrder,
                      isDark: isDark,
                      onEditBank: onEditBank,
                      onStatusUpdated: onStatusUpdated,
                    )
                  else
                    _buildCard(
                      isDark: isDark,
                      borderColor: isDark ? const Color(0xFF2C3240) : const Color(0xFFFFF0EA),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isEn ? 'Pickup Progress' : 'Tiến độ lấy món',
                                style: TextStyle(
                                  color: isDark ? Colors.white : const Color(0xFF101828),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                isEn ? 'Step $stepNum/5' : 'Bước $stepNum/5',
                                style: const TextStyle(
                                  color: Color(0xFFFC6011),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          OrderFiveStepStepper(currentStep: stepNum, isDark: isDark),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // 2. Store info
                  _buildCard(
                    isDark: isDark,
                    borderColor: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF4EE),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.home_outlined, color: Color(0xFFFC6011), size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentOrder.restaurantName,
                                    style: TextStyle(
                                      color: isDark ? Colors.white : const Color(0xFF101828),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isEn ? 'Pickup point' : 'Điểm lấy món',
                                      style: const TextStyle(
                                        color: Color(0xFF00A86B),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (currentOrder.restaurantAddress.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            currentOrder.restaurantAddress,
                            style: TextStyle(
                              color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                              fontSize: 13,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    showContactRestaurantDialog(
                                      context: context,
                                      restaurantName: currentOrder.restaurantName,
                                      phone: currentOrder.restaurantPhone,
                                      isDark: isDark,
                                    );
                                  },
                                  icon: const Icon(Icons.call_outlined, color: Color(0xFFFC6011), size: 16),
                                  label: Text(
                                    isEn ? 'Call store' : 'Gọi quán',
                                    style: const TextStyle(
                                      color: Color(0xFF344054),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: isDark ? const Color(0xFF3B4052) : const Color(0xFFE4E7EC),
                                    ),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    // 1. Tìm tọa độ điểm đến của quán
                                    double? sLat = currentOrder.lat;
                                    double? sLng = currentOrder.lng;

                                    if (sLat == null || sLng == null) {
                                      try {
                                        final stores = await CategoryService.fetchRestaurantsFromDB();
                                        final matched = stores.firstWhere(
                                          (s) => s['maQuan'] == currentOrder.restaurantId || s['tenQuan'] == currentOrder.restaurantName,
                                          orElse: () => null,
                                        );
                                        if (matched != null) {
                                          sLat = (matched['lat'] as num?)?.toDouble();
                                          sLng = (matched['lng'] as num?)?.toDouble();
                                        }
                                      } catch (_) {}
                                    }

                                    // Tọa độ mặc định an toàn nếu chưa cập nhật GPS quán
                                    sLat ??= 10.7812;
                                    sLng ??= 106.6985;

                                    final storePos = LatLng(sLat, sLng);

                                    final mapProvider = Provider.of<MapProvider>(context, listen: false);
                                    final rootNav = Navigator.of(context, rootNavigator: true);
                                    final tabState = context.findAncestorStateOfType<MainTabViewState>() ??
                                        MainTabViewState.activeInstance;

                                    // 2. Đóng bottom sheet & pop toàn bộ màn hình phủ lên trên MainTabView về thẳng Home Map
                                    Navigator.pop(context);
                                    rootNav.popUntil((route) => route.isFirst);

                                    // 3. Chuyển Tab về Home Map (Tab 2)
                                    tabState?.changeTab(2, popToRoot: true);

                                    // 4. Kích hoạt tính năng Dẫn đường trên MapProvider
                                    final routeInfo = await OrderRouteStorage.getOrderRoute(currentOrder.orderId);
                                    await mapProvider.navigateToOrderStore(
                                      orderId: currentOrder.orderId,
                                      storeName: currentOrder.restaurantName,
                                      storeAddress: currentOrder.restaurantAddress,
                                      storeLatLng: storePos,
                                      destinationLatLng: routeInfo != null ? LatLng(routeInfo.destLat, routeInfo.destLng) : null,
                                      destinationName: routeInfo?.destName,
                                      destinationAddress: routeInfo?.destAddress,
                                      pickupTime: currentOrder.pickupTime,
                                      status: currentOrder.status,
                                    );

                                    final toastCtx = tabState != null && tabState.mounted ? tabState.context : null;
                                    if (toastCtx != null) {
                                      CustomToast.showSuccess(toastCtx, "Đang dẫn đường đến ${currentOrder.restaurantName}");
                                    }
                                  },
                                  icon: const Icon(Icons.near_me_outlined, color: Color(0xFFFC6011), size: 16),
                                  label: Text(
                                    isEn ? 'Directions' : 'Dẫn đường',
                                    style: const TextStyle(
                                      color: Color(0xFFFC6011),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFF4EE),
                                    side: const BorderSide(color: Color(0xFFFFE5D6)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final storeId = currentOrder.restaurantId ?? 0;
                              if (storeId <= 0) {
                                CustomToast.show(
                                  context,
                                  message: 'Không tìm thấy thông tin cửa hàng của đơn này',
                                  isError: true,
                                );
                                return;
                              }
                              final chatProvider = context.read<ChatProvider>();
                              final conv = await chatProvider.openConversation(storeId);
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
                                    maQuan: storeId,
                                    title: currentOrder.restaurantName,
                                    initialOrderId: currentOrder.orderId,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFFFC6011), size: 16),
                            label: Text(
                              isEn ? 'Chat with store' : 'Nhắn tin với cửa hàng',
                              style: const TextStyle(
                                color: Color(0xFFFC6011),
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFF4EE),
                              side: const BorderSide(color: Color(0xFFFFE5D6)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Items list
                  _buildCard(
                    isDark: isDark,
                    borderColor: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn
                              ? 'ORDERED ITEMS (${currentOrder.items.length})'
                              : 'MÓN ĂN ĐÃ ĐẶT (${currentOrder.items.length} MÓN)',
                          style: TextStyle(
                            color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...currentOrder.items.map((item) {
                          final name = item['tenMonAn'] ?? item['foodName'] ?? item['name'] ?? 'Món ăn';
                          final qty = item['soLuong'] ?? item['quantity'] ?? 1;
                          final price = (item['gia'] ?? item['price'] ?? 0).toDouble();
                          final itemTotal = (price * qty).toInt();
                          final formattedItemTotal =
                              '${itemTotal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SmartNetworkImage(
                                    imageUrl: (item['img'] ?? item['image'] ?? item['hinhAnh'] ?? '').toString(),
                                    width: 44,
                                    height: 44,
                                    fit: BoxFit.cover,
                                    borderRadius: BorderRadius.circular(12),
                                    placeholderIcon: Icons.lunch_dining_rounded,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$qty × $name',
                                        style: TextStyle(
                                          color: isDark ? Colors.white : const Color(0xFF101828),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFECFDF3),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              isEn ? 'Takeaway' : 'Đóng gói mang về',
                                              style: const TextStyle(
                                                color: Color(0xFF00A86B),
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                              onNavigateToItem(item, currentOrder);
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFF4EE),
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: const Color(0xFFFFE5D6)),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    isEn ? 'View item' : 'Đi đến sản phẩm',
                                                    style: const TextStyle(
                                                      color: Color(0xFFFC6011),
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 2),
                                                  const Icon(Icons.arrow_forward_ios_rounded,
                                                      color: Color(0xFFFC6011), size: 9),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formattedItemTotal,
                                  style: TextStyle(
                                    color: isDark ? Colors.white : const Color(0xFF101828),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 4. Payment summary
                  _buildCard(
                    isDark: isDark,
                    borderColor: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'PAYMENT DETAILS' : 'CHI TIẾT THANH TOÁN',
                          style: TextStyle(
                            color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _paymentRow(
                          label: isEn ? 'Subtotal' : 'Tiền món ăn',
                          value: formattedTotal,
                          isDark: isDark,
                          isBold: false,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEn ? 'Payment method' : 'Hình thức thanh toán',
                              style: TextStyle(
                                color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                currentOrder.paymentMethod.toUpperCase() == 'MOMO'
                                    ? (isEn ? 'MoMo Wallet' : 'Ví MoMo')
                                    : 'VietQR / PayOS',
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF00A86B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(
                          height: 1,
                          color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEn ? 'Total payment' : 'Tổng thanh toán',
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFF101828),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              formattedTotal,
                              style: const TextStyle(
                                color: Color(0xFFFC6011),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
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
          ),

          // Bottom action bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B1E28) : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                ),
              ),
            ),
            child: Row(
              children: [
                if (stepNum >= 1 && stepNum <= 2 && !isCancelled) ...[
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onCancelOrder(currentOrder);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: isDark ? const Color(0xFF3B4052) : const Color(0xFFFFD4D4),
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          isEn ? 'Cancel order' : 'Hủy đơn',
                          style: const TextStyle(color: Color(0xFFD92D20), fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC6011),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(
                        isEn ? 'Close' : 'Đóng',
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentRow({
    required String label,
    required String value,
    required bool isDark,
    required bool isBold,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF101828),
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared card decoration helper
// ─────────────────────────────────────────────────────────────────────────────
Widget _buildCard({
  required bool isDark,
  required Color borderColor,
  required Widget child,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1B1E28) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: borderColor, width: 1.2),
    ),
    child: child,
  );
}
