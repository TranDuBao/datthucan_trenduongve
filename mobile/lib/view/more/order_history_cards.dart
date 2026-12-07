import 'package:flutter/material.dart';
import '../../common_widget/smart_network_image.dart';
import '../../services/order_service.dart';
import '../../widgets/order_progress_stepper.dart';
import '../../common/format_utils.dart';
import 'order_history_widgets.dart';

// Shared Helper: Food Thumbnail + Name + Store
Widget _buildFoodThumbnailRow({
  required dynamic firstItem,
  required int qty,
  required String summary,
  required String restaurantName,
  required bool isDark,
  required VoidCallback onTap,
  Widget? trailingBadge,
}) {
  final rawImg = firstItem != null
      ? (firstItem['img'] ?? firstItem['image'] ?? firstItem['hinhAnh'] ?? '')
      : '';

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? const Color(0xFF3B4052) : const Color(0xFFEAECF0),
              width: 1,
            ),
          ),
          child: SmartNetworkImage(
            imageUrl: rawImg.toString(),
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(12),
            placeholderIcon: Icons.fastfood_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${qty}x ',
                            style: const TextStyle(
                              color: Color(0xFFFC6011),
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                            ),
                          ),
                          TextSpan(
                            text: summary,
                            style: TextStyle(
                              color: isDark ? Colors.white : const Color(0xFF101828),
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFFFC6011)),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    Icons.storefront_rounded,
                    size: 14,
                    color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      restaurantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (trailingBadge != null) trailingBadge,
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// Active Order Card (Đang chuẩn bị / chờ lấy)
class ActiveOrderCard extends StatelessWidget {
  final OrderServiceModel order;
  final bool isDark;
  final VoidCallback onCancel;
  final VoidCallback onShowDetail;
  final void Function(dynamic item, OrderServiceModel order) onNavigateToItem;

  const ActiveOrderCard({
    super.key,
    required this.order,
    required this.isDark,
    required this.onCancel,
    required this.onShowDetail,
    required this.onNavigateToItem,
  });

  @override
  Widget build(BuildContext context) {
    final stepNum = OrderProgressStepper.getStepFromStatus(order.status);
    final formattedTotal = formatOrderTotal(order.totalAmount);
    final (:qty, :summary) = buildFoodSummary(order.items);

    String stepTitle = context.l10n.orderStepTitlePlaced;
    String stepSubText = context.l10n.orderStepSubPlaced;
    if (stepNum == 2) {
      stepTitle = context.l10n.orderStepTitleConfirmed;
      final formattedPickup = formatPickupTime(order.pickupTime);
      stepSubText = formattedPickup.isNotEmpty ? context.l10n.orderStepSubConfirmedPickup(formattedPickup) : context.l10n.orderStepSubConfirmedApproved;
    } else if (stepNum == 3) {
      stepTitle = context.l10n.orderStepTitlePreparing;
      stepSubText = context.l10n.orderStepSubPreparing;
    } else if (stepNum == 4) {
      stepTitle = context.l10n.orderStepTitleReady;
      stepSubText = context.l10n.orderStepSubReady;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1E28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2EB),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#DH${order.orderId}',
                        style: const TextStyle(
                          color: Color(0xFFFC6011),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (order.createdAt.isNotEmpty)
                      Flexible(
                        child: Text(
                          formatDateTimeShort(order.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFF8A90A2) : const Color(0xFF667085),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Text(
                    '${context.l10n.orderTotalLabel} ',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF707688) : const Color(0xFF98A2B3),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF101828),
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildFoodThumbnailRow(
            firstItem: order.items.isNotEmpty ? order.items[0] : null,
            qty: qty,
            summary: summary,
            restaurantName: order.restaurantName,
            isDark: isDark,
            onTap: () => onNavigateToItem(
              order.items.isNotEmpty ? order.items[0] : null,
              order,
            ),
            trailingBadge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                context.l10n.orderSelfPickup,
                style: TextStyle(color: Color(0xFF00A86B), fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (order.pickupTime.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF231D1A) : const Color(0xFFFFF4EE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule_rounded, color: Color(0xFFFC6011), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${Localizations.localeOf(context).languageCode == 'en' ? 'Pickup' : 'Hẹn lấy'}: ${formatPickupDateTime(order.pickupTime)}',
                    style: const TextStyle(
                      color: Color(0xFFFC6011),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Step indicator row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: Color(0xFFFC6011), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    stepTitle,
                    style: const TextStyle(
                      color: Color(0xFFFC6011),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stepSubText,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isDark ? const Color(0xFF707688) : const Color(0xFF667085),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          OrderFiveStepStepper(currentStep: stepNum, isDark: isDark),

          const SizedBox(height: 16),

          // Action buttons
          Row(
            children: [
              if (stepNum <= 2) ...[
                Expanded(
                  child: SizedBox(
                    height: 38,
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: isDark ? const Color(0xFF3B4052) : const Color(0xFFFFD4D4),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        context.l10n.orderCancelBtn,
                        style: TextStyle(
                          color: isDark ? const Color(0xFFF04438) : const Color(0xFFD92D20),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],

              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: onShowDetail,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: const Color(0xFFFC6011),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      context.l10n.commonViewDetail,
                      style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Completed Order Card (Đã lấy hàng)
class CompletedOrderCard extends StatelessWidget {
  final OrderServiceModel order;
  final bool isDark;
  final bool isReviewed;
  final VoidCallback onReview;
  final VoidCallback onShowDetail;
  final void Function(dynamic item, OrderServiceModel order) onNavigateToItem;

  const CompletedOrderCard({
    super.key,
    required this.order,
    required this.isDark,
    required this.isReviewed,
    required this.onReview,
    required this.onShowDetail,
    required this.onNavigateToItem,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTotal = formatOrderTotal(order.totalAmount);
    final (:qty, :summary) = buildFoodSummary(order.items);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1E28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#DH${order.orderId}',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (order.createdAt.isNotEmpty)
                      Flexible(
                        child: Text(
                          formatDateTimeShort(order.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFF707688) : const Color(0xFF98A2B3),
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF101828),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2EB),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      context.l10n.orderStatusBadgePickedUp,
                      style: TextStyle(
                        color: Color(0xFFFC6011),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildFoodThumbnailRow(
            firstItem: order.items.isNotEmpty ? order.items[0] : null,
            qty: qty,
            summary: summary,
            restaurantName: order.restaurantName,
            isDark: isDark,
            onTap: () => onNavigateToItem(
              order.items.isNotEmpty ? order.items[0] : null,
              order,
            ),
          ),

          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: onReview,
                    icon: Icon(
                      isReviewed ? Icons.check_circle_rounded : Icons.star_rounded,
                      color: isReviewed ? const Color(0xFF10B981) : const Color(0xFFFFB000),
                      size: 14,
                    ),
                    label: Text(
                      isReviewed ? context.l10n.orderReviewedBtn : context.l10n.orderReviewBtn,
                      style: TextStyle(
                        color: isReviewed ? const Color(0xFF10B981) : const Color(0xFFFFB000),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      side: BorderSide(
                        color: isReviewed ? const Color(0xFF10B981) : const Color(0xFFFFB000),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: onShowDetail,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: const Color(0xFFFC6011),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      context.l10n.commonViewDetail,
                      style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Cancelled Order Card (Đã hủy)
class CancelledOrderCard extends StatelessWidget {
  final OrderServiceModel order;
  final bool isDark;
  final VoidCallback onShowDetail;
  final void Function(dynamic item, OrderServiceModel order) onNavigateToItem;
  final void Function(OrderServiceModel order)? onReorder;

  const CancelledOrderCard({
    super.key,
    required this.order,
    required this.isDark,
    required this.onShowDetail,
    required this.onNavigateToItem,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTotal = formatOrderTotal(order.totalAmount);
    final (:qty, :summary) = buildFoodSummary(order.items);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1E28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C3240) : const Color(0xFFF2F4F7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#DH${order.orderId}',
                        style: TextStyle(
                          color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (order.createdAt.isNotEmpty)
                      Flexible(
                        child: Text(
                          formatDateTimeShort(order.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFF707688) : const Color(0xFF98A2B3),
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF101828),
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3F2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      context.l10n.orderStatusBadgeCancelled,
                      style: TextStyle(color: Color(0xFFF04438), fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildFoodThumbnailRow(
            firstItem: order.items.isNotEmpty ? order.items[0] : null,
            qty: qty,
            summary: summary,
            restaurantName: order.restaurantName,
            isDark: isDark,
            onTap: () => onNavigateToItem(
              order.items.isNotEmpty ? order.items[0] : null,
              order,
            ),
          ),

          if (order.refundStatus != null) ...[
            const SizedBox(height: 8),
            () {
              final isDone = order.refundStatus == 'HOAN_TIEN_THANH_CONG';
              final isWait = order.refundStatus == 'CHO_KHACH_XAC_NHAN';
              final isDisp = order.refundStatus == 'TRANH_CHAP';
              final amt = formatOrderTotal(order.refundAmount ?? 0);
              final bg = isDone ? (isDark ? const Color(0xFF0F291E) : const Color(0xFFECFDF3))
                  : isWait ? (isDark ? const Color(0xFF0C243B) : const Color(0xFFF0F9FF))
                  : isDisp ? (isDark ? const Color(0xFF2E1715) : const Color(0xFFFEF2F2))
                  : (isDark ? const Color(0xFF2E200C) : const Color(0xFFFFF6ED));
              final border = isDone ? const Color(0xFF6CE9A6) : isWait ? const Color(0xFF7DD3FC) : isDisp ? const Color(0xFFFDA29B) : const Color(0xFFFDB022);
              final fg = isDone ? (isDark ? const Color(0xFF6CE9A6) : const Color(0xFF027A48))
                  : isWait ? (isDark ? const Color(0xFF38BDF8) : const Color(0xFF0284C7))
                  : isDisp ? (isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626))
                  : (isDark ? const Color(0xFFFDB022) : const Color(0xFFB54708));
              final isEn = Localizations.localeOf(context).languageCode == 'en';
              final text = isDone
                  ? (isEn ? 'Refunded $amt to bank account' : 'Đã hoàn $amt vào TK ngân hàng')
                  : isWait
                      ? (isEn ? 'Store sent refund receipt $amt - Pending confirmation' : 'Quán đã gửi biên lai hoàn $amt - Chờ xác nhận')
                      : isDisp
                          ? context.l10n.orderRefundDisputedBanner(amt)
                          : context.l10n.orderRefundingBanner(amt);
              final icon = isDone ? Icons.check_circle_rounded : isWait ? Icons.receipt_long_rounded : isDisp ? Icons.warning_amber_rounded : Icons.hourglass_top_rounded;

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onShowDetail,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border, width: 0.9)),
                    child: Row(
                      children: [
                        Icon(icon, size: 14, color: fg),
                        const SizedBox(width: 8),
                        Expanded(child: Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg))),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right_rounded, size: 16, color: fg.withValues(alpha: 0.8)),
                      ],
                    ),
                  ),
                ),
              );
            }(),
          ],

          const SizedBox(height: 12),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed: onShowDetail,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: isDark ? const Color(0xFF1E222D) : const Color(0xFFF9FAFB),
                      side: BorderSide(
                        color: isDark ? const Color(0xFF2C3240) : const Color(0xFFEAECF0),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      context.l10n.commonViewDetail,
                      style: TextStyle(
                        color: isDark ? const Color(0xFFD0D4E0) : const Color(0xFF344054),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: () => onReorder != null
                        ? onReorder!(order)
                        : onNavigateToItem(order.items.isNotEmpty ? order.items[0] : null, order),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: const Color(0xFFFC6011),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      context.l10n.orderReorderBtn,
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Unpaid Order Card (Chờ thanh toán QR - Quán chưa tiếp nhận)
class UnpaidOrderCard extends StatelessWidget {
  final OrderServiceModel order;
  final bool isDark;
  final VoidCallback onCancel;
  final VoidCallback onShowDetail;
  final void Function(dynamic item, OrderServiceModel order) onNavigateToItem;

  const UnpaidOrderCard({
    super.key,
    required this.order,
    required this.isDark,
    required this.onCancel,
    required this.onShowDetail,
    required this.onNavigateToItem,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTotal = formatOrderTotal(order.totalAmount);
    final (:qty, :summary) = buildFoodSummary(order.items);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1E28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF59E0B).withOpacity(0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#DH${order.orderId}',
                        style: const TextStyle(
                          color: Color(0xFFD97706),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (order.createdAt.isNotEmpty)
                      Flexible(
                        child: Text(
                          formatDateTimeShort(order.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? const Color(0xFF8A90A2) : const Color(0xFF667085),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Text(
                    '${context.l10n.orderTotalLabel} ',
                    style: TextStyle(
                      color: isDark ? const Color(0xFF707688) : const Color(0xFF98A2B3),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    formattedTotal,
                    style: TextStyle(
                      color: isDark ? Colors.white : const Color(0xFF101828),
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          _buildFoodThumbnailRow(
            firstItem: order.items.isNotEmpty ? order.items[0] : null,
            qty: qty,
            summary: summary,
            restaurantName: order.restaurantName,
            isDark: isDark,
            onTap: () => onNavigateToItem(
              order.items.isNotEmpty ? order.items[0] : null,
              order,
            ),
            trailingBadge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                context.l10n.orderStatusUnpaid,
                style: const TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (order.pickupTime.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF231D1A) : const Color(0xFFFFF4EE),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule_rounded, color: Color(0xFFFC6011), size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${Localizations.localeOf(context).languageCode == 'en' ? 'Pickup' : 'Hẹn lấy'}: ${formatPickupDateTime(order.pickupTime)}',
                    style: const TextStyle(
                      color: Color(0xFFFC6011),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Unpaid Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.25)),
            ),
            child: Row(
              children: [
                const Icon(Icons.pending_actions_rounded, color: Color(0xFFD97706), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'en'
                        ? 'Unpaid VietQR order • Store has not accepted order'
                        : 'Đơn hàng chưa thanh toán VietQR • Quán chưa nhận đơn',
                    style: const TextStyle(
                      color: Color(0xFFB45309),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Actions Row
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.close_rounded, color: Color(0xFFD92D20), size: 14),
                    label: Text(
                      context.l10n.orderCancelButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFFD92D20), fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: const Color(0xFFFEE4E2).withOpacity(0.3),
                      side: const BorderSide(color: Color(0xFFFDA29B)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed: onShowDetail,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: const Color(0xFFFC6011),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      context.l10n.commonViewDetail,
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
