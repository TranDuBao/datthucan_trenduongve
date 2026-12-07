import 'package:flutter/material.dart';
import 'package:food_route/common/color_extension.dart';
import '../../common/format_utils.dart';
import 'package:food_route/common_widget/round_button.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/map_provider.dart';
import '../../services/order_service.dart';
import '../../services/member_points_service.dart';
import '../../widgets/custom_toast.dart';
import '../../widgets/vietqr_payment_modal.dart';
import '../../widgets/payment_success_modal.dart';
import '../../common_widget/smart_network_image.dart';
import '../../widgets/single_restaurant_warning_modal.dart';
import '../../widgets/guest_login_dialog.dart';
import '../../widgets/custom_date_picker_sheet.dart';
import '../../widgets/custom_time_picker_sheet.dart';
import 'checkout_message_view.dart';
import 'order_history_view.dart';
import '../main_tabview/main_tabview.dart';
import '../../services/order_route_storage.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final List<Map<String, String>> paymentArr = [
    {"name": "Thanh toán qua VietQR / PayOS", "code": "PAYOS"},
  ];

  int selectMethod = 0;
  bool isSubmitting = false;
  bool _orderCompleted = false;
  bool _useMemberPoints = false;
  MemberPointsInfo? _memberPoints;
  final TextEditingController _orderNoteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMemberPoints();
  }

  Future<void> _loadMemberPoints() async {
    final info = await MemberPointsService.fetchMyPoints();
    if (!mounted) return;
    setState(() => _memberPoints = info);
  }

  int _calcPointsDiscount(double amountAfterVoucher) {
    if (!_useMemberPoints || _memberPoints == null || _memberPoints!.diemKhaDung <= 0 || amountAfterVoucher <= 0) {
      return 0;
    }
    final maxDiscount = (amountAfterVoucher * 0.5).floor();
    final maxPts = maxDiscount ~/ 10;
    final usedPts = _memberPoints!.diemKhaDung < maxPts ? _memberPoints!.diemKhaDung : maxPts;
    return usedPts * 10;
  }

  @override
  void dispose() {
    _orderNoteController.dispose();
    super.dispose();
  }

  String _fmt(int v) => v
      .toString()
      .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final pickupDateTime = cart.combinedPickupDateTime;
    final restaurantIds = cart.restaurantIds;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && !_orderCompleted) {
          try {
            context.read<MapProvider>().cancelStopoverOrder();
          } catch (_) {}
        }
      },
      child: Scaffold(
        backgroundColor: TColor.bgOf(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 46),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (!_orderCompleted) {
                          try {
                            context.read<MapProvider>().cancelStopoverOrder();
                          } catch (_) {}
                        }
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: TColor.primaryTextOf(context), size: 20),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.l10n.checkoutPreOrderTitle,
                        style: TextStyle(
                          color: TColor.primaryTextOf(context),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Danh sách quán trong đơn & món ăn ──
              ...restaurantIds.map((resId) {
                final resName = cart.restaurantName(resId);
                final resAddress = cart.restaurantAddress(resId);
                final resItems = cart.itemsForRestaurant(resId);
                final subTotal = cart.subTotalForRestaurant(resId).toInt();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: TColor.cardOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: TColor.borderOf(context)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header quán
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: TColor.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.storefront_rounded, color: TColor.primary, size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    resName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: TColor.primaryTextOf(context),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (resAddress.isNotEmpty) ...[
                                    const SizedBox(height: 1),
                                    Text(
                                      resAddress,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: TColor.secondaryTextOf(context),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "${_fmt(subTotal)}đ",
                              style: TextStyle(
                                color: TColor.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(color: TColor.borderOf(context), height: 1),
                        const SizedBox(height: 8),

                        // Danh sách món ăn của quán này với hình ảnh trực quan
                        ...resItems.map((item) {
                          final itemTotal = (item.price * item.quantity).toInt();
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: SmartNetworkImage(
                                    imageUrl: item.image,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.foodName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: TColor.primaryTextOf(context),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (item.size.isNotEmpty || item.note.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          [if (item.size.isNotEmpty) item.size, if (item.note.isNotEmpty) item.note].join(" • "),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: TColor.primary,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 2),
                                      Text(
                                        "x${item.quantity}  •  ${_fmt(item.price.toInt())}đ",
                                        style: TextStyle(
                                          color: TColor.secondaryTextOf(context),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  "${_fmt(itemTotal)}đ",
                                  style: TextStyle(
                                    color: TColor.primaryTextOf(context),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),

              // Selected Pickup Time Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.alarm_on_rounded, color: TColor.primary, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          context.l10n.checkoutPickupTimeScheduled,
                          style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: TColor.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: TColor.primary.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                              onTap: () {
                                CustomTimePickerSheet.show(
                                  context: context,
                                  initialTime: cart.selectedTime,
                                  selectedDate: cart.selectedDate,
                                  onTimeSelected: (pickedTime) {
                                    cart.setPickupTime(pickedTime);
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Text(
                                      "${pickupDateTime.hour.toString().padLeft(2, '0')}:${pickupDateTime.minute.toString().padLeft(2, '0')}",
                                      style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 16, fontWeight: FontWeight.w800),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(Icons.edit_rounded, size: 15, color: TColor.primary),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            color: TColor.primary.withOpacity(0.3),
                          ),
                          InkWell(
                            borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                            onTap: () {
                              CustomDatePickerSheet.show(
                                context: context,
                                initialDate: cart.selectedDate,
                                onDateSelected: (pickedDate) {
                                  cart.setPickupDate(pickedDate);
                                },
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded, size: 15, color: TColor.primary),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${pickupDateTime.day}/${pickupDateTime.month}/${pickupDateTime.year}",
                                    style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Container(decoration: BoxDecoration(color: TColor.borderOf(context).withOpacity(0.3)), height: 8),

              // Ghi chú cho quán
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TColor.cardOf(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: TColor.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.edit_note_rounded, color: TColor.primary, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            "Ghi chú cho quán",
                            style: TextStyle(
                              color: TColor.primaryTextOf(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _orderNoteController,
                        maxLines: 2,
                        style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 13),
                        decoration: InputDecoration(
                          hintText: "Ví dụ: ít đường, lấy thêm muỗng nĩa, ghé sau 10 phút...",
                          hintStyle: TextStyle(
                            color: TColor.secondaryTextOf(context).withOpacity(0.6),
                            fontSize: 12,
                          ),
                          filled: true,
                          fillColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2A2E3B) : const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: TColor.borderOf(context)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: TColor.borderOf(context)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Color(0xFFFF4D00)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(decoration: BoxDecoration(color: TColor.borderOf(context).withOpacity(0.3)), height: 8),

              // Payment Method Selection
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.checkoutPaymentMethod,
                      style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(paymentArr.length, (index) {
                      final pObj = paymentArr[index];
                      final isSelected = selectMethod == index;
                      return GestureDetector(
                        onTap: () => setState(() => selectMethod = index),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: TColor.cardOf(context),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? TColor.primary : TColor.borderOf(context),
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                index == 0 ? Icons.qr_code_2_rounded : Icons.payments_rounded,
                                color: isSelected ? TColor.primary : TColor.secondaryTextOf(context),
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(pObj["code"] == "PAYOS" ? context.l10n.checkoutPayWithVietQR : pObj["name"]!,
                                  style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 13, fontWeight: FontWeight.w600))),
                              Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                  color: TColor.primary, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              Container(decoration: BoxDecoration(color: TColor.borderOf(context).withOpacity(0.3)), height: 8),

              // Order Total Summary
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.checkoutDishSubtotal, style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13)),
                        Text("${_fmt(cart.subTotal.toInt())}đ",
                            style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (cart.discountAmount > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [
                            const Icon(Icons.confirmation_number_rounded, color: Color(0xFF10B981), size: 14),
                            const SizedBox(width: 4),
                            Text(context.l10n.checkoutDiscountWithCode(cart.appliedVoucherCode ?? ''),
                                style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.w700)),
                          ]),
                          Text("-${_fmt(cart.discountAmount.toInt())}đ",
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (_memberPoints != null && _memberPoints!.diemKhaDung > 0) ...[
                      Builder(builder: (context) {
                        final isVi = Localizations.localeOf(context).languageCode == 'vi';
                        final estDiscount = _calcPointsDiscount(cart.total);
                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isVi
                                            ? 'Dùng điểm thành viên (${_memberPoints!.diemKhaDung} điểm)'
                                            : 'Redeem member points (${_memberPoints!.diemKhaDung} pts)',
                                        style: TextStyle(
                                          color: TColor.primaryTextOf(context),
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        isVi
                                            ? '100 điểm = 1.000đ (tối đa 50% đơn)'
                                            : '100 pts = 1,000đ (up to 50% off)',
                                        style: TextStyle(
                                          color: TColor.secondaryTextOf(context),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: _useMemberPoints,
                                  activeTrackColor: TColor.primary,
                                  onChanged: (val) => setState(() => _useMemberPoints = val),
                                ),
                              ],
                            ),
                            if (_useMemberPoints && estDiscount > 0)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      isVi ? 'Giảm từ điểm thành viên' : 'Points discount',
                                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      '-${_fmt(estDiscount)}đ',
                                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 13, fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      }),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.checkoutDeliveryFee, style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13)),
                        Text(context.l10n.checkoutFreeSelfPickup, style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: TColor.borderOf(context), height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(context.l10n.checkoutTotalPayment, style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 15, fontWeight: FontWeight.w800)),
                        Text("${_fmt((cart.total - _calcPointsDiscount(cart.total)).clamp(0, double.infinity).toInt())}đ",
                            style: TextStyle(color: TColor.primary, fontSize: 20, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                child: isSubmitting
                    ? Center(child: CircularProgressIndicator(color: TColor.primary))
                    : RoundButton(
                        title: context.l10n.checkoutCompleteOrder,
                        onPressed: _handlePlaceOrders,
                      ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Tách đơn theo quán → gọi API song song → hiển thị kết quả lần lượt.
  Future<void> _handlePlaceOrders() async {
    if (isSubmitting) return;
    if (GuestLoginDialog.checkGuestAndPrompt(
      context,
      featureName: "đặt hàng",
      customMessage: "Vui lòng đăng nhập tài khoản để thanh toán và hoàn tất đặt hàng.",
    )) {
      return;
    }
    final cart = context.read<CartProvider>();
    final methodCode = paymentArr[selectMethod]["code"]!;
    final restaurantIds = cart.restaurantIds;
    if (restaurantIds.isEmpty) return;

    if (restaurantIds.length > 1) {
      final firstResName = cart.restaurantName(restaurantIds.first);
      final secondResName = cart.restaurantName(restaurantIds[1]);
      SingleRestaurantWarningModal.show(
        context: context,
        existingRestaurantName: firstResName,
        newRestaurantName: secondResName,
        onClearAndOrder: () {
          cart.clearRestaurant(restaurantIds.first);
        },
      );
      return;
    }

    setState(() => isSubmitting = true);

    // Gọi API song song — mỗi quán tạo 1 đơn riêng
    final futures = restaurantIds.asMap().entries.map((entry) {
      final resId = entry.value;
      final resItems = cart.itemsForRestaurant(resId);
      final resSubTotal = cart.subTotalForRestaurant(resId);
      // Voucher chỉ áp dụng cho quán đầu tiên
      final isFirst = entry.key == 0;
      final discount = isFirst ? cart.discountAmount : 0.0;
      final afterVoucher = (resSubTotal - discount).clamp(0.0, double.infinity);
      final ptsDiscount = isFirst ? _calcPointsDiscount(afterVoucher).toDouble() : 0.0;
      final finalTotal = (afterVoucher - ptsDiscount).clamp(0.0, double.infinity);

      final orderNote = _orderNoteController.text.trim();

      return OrderService.createPreOrder(
        restaurantId: resId,
        pickupTime: cart.combinedPickupDateTime,
        items: resItems,
        totalAmount: finalTotal,
        paymentMethod: methodCode,
        voucherCode: isFirst ? cart.appliedVoucherCode : null,
        voucherId: isFirst ? cart.appliedVoucherId : null,
        note: orderNote.isNotEmpty ? orderNote : null,
        usePoints: isFirst ? _useMemberPoints : false,
      );
    }).toList();

    final results = await Future.wait(futures);

    if (!mounted) return;
    setState(() => isSubmitting = false);

    final successOrders = <Map<String, dynamic>>[];
    final failMessages = <String>[];

    for (int i = 0; i < results.length; i++) {
      if (results[i]['success'] == true) {
        successOrders.add(results[i]['data'] as Map<String, dynamic>);
      } else {
        final resName = cart.restaurantName(restaurantIds[i]);
        failMessages.add("$resName: ${results[i]['message'] ?? 'Thất bại'}");
      }
    }

    if (successOrders.isNotEmpty) {
      cart.clearCart();
      if (failMessages.isNotEmpty && mounted) {
        CustomToast.showError(context,
            "Đặt thành công một số quán. Thất bại:\n${failMessages.join('\n')}");
      }
      _showOrderResults(successOrders);
    } else {
      final msg = failMessages.isNotEmpty
          ? failMessages.first
          : 'Đặt món thất bại. Vui lòng thử lại!';
      CustomToast.showError(context, msg);
    }
  }

  void _showOrderResults(List<Map<String, dynamic>> orders) {
    if (!mounted || orders.isEmpty) return;
    final orderData = orders.first;
    final remaining = orders.skip(1).toList();
    final payment = orderData['payment'];
    final hasQr = payment != null &&
        payment['qrUrl'] != null &&
        payment['qrUrl'].toString().isNotEmpty;

    void showNext() => _showOrderResults(remaining);

    void showSuccessModal([Map<String, dynamic>? updatedData]) async {
      _orderCompleted = true;
      final mapProv = context.read<MapProvider>();
      final store = mapProv.selectedStopoverStore;
      final finalOrderData = {
        if (store != null) ...store,
        ...orderData,
        if (updatedData != null) ...updatedData,
      };

      try {
        await mapProv.setActiveStopoverOrder(finalOrderData);
        final rawId = finalOrderData['id'] ?? finalOrderData['maDonHang'] ?? finalOrderData['orderId'];
        final oId = int.tryParse(rawId?.toString() ?? '');
        if (oId != null && mapProv.destinationPlace != null) {
          await OrderRouteStorage.saveOrderRoute(OrderRouteInfo(
            orderId: oId,
            destLat: mapProv.destinationPlace!.latLng.latitude,
            destLng: mapProv.destinationPlace!.latLng.longitude,
            destName: mapProv.destinationPlace!.name,
            destAddress: mapProv.destinationPlace!.address,
            originLat: mapProv.originPlace?.latLng.latitude,
            originLng: mapProv.originPlace?.latLng.longitude,
            originName: mapProv.originPlace?.name,
          ));
        }
      } catch (_) {}

      final action = await PaymentSuccessModal.show(
        context: context,
        orderData: finalOrderData,
      );

      if (!mounted) return;

      if (remaining.isNotEmpty) {
        showNext();
        return;
      }

      final mainTabState = context.findAncestorStateOfType<MainTabViewState>();
      if (action == PaymentSuccessAction.viewOrder) {
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
        }
        mainTabState?.changeTab(2, popToRoot: true);
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(builder: (_) => const OrderHistoryView()),
        );
      } else {
        if (Navigator.of(context, rootNavigator: true).canPop()) {
          Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
        }
        mainTabState?.changeTab(2, popToRoot: true);
        try {
          mapProv.setActiveStopoverOrder(finalOrderData);
        } catch (_) {}
      }
    }

    void showFallbackSuccessSheet() {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => CheckoutMessageView(orderData: orderData),
      ).then((_) => showNext());
    }

    if (hasQr) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        builder: (_) => VietQRPaymentModal(
          orderData: orderData,
          onPaymentSuccess: (verified) => showSuccessModal(verified),
        ),
      );
    } else {
      showFallbackSuccessSheet();
    }
  }
}
