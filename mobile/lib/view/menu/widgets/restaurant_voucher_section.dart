import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../common/color_extension.dart';
import '../../../common/format_utils.dart';
import '../../../services/voucher_service.dart';

class RestaurantVoucherSection extends StatelessWidget {
  final List<VoucherModel> storeVouchers;
  final Set<int> collectedVoucherIds;
  final bool isLoadingVouchers;
  final String Function(double) formatVnd;
  final ValueChanged<int> onVoucherCollected;

  const RestaurantVoucherSection({
    super.key,
    required this.storeVouchers,
    required this.collectedVoucherIds,
    required this.isLoadingVouchers,
    required this.formatVnd,
    required this.onVoucherCollected,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingVouchers || storeVouchers.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.storePromotions,
          style: TextStyle(
            color: TColor.primaryTextOf(context),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: storeVouchers.length,
            itemBuilder: (context, index) {
              final v = storeVouchers[index];
              final isCollected = collectedVoucherIds.contains(v.id);
              final isEn = Localizations.localeOf(context).languageCode == 'en';
              final discountText = v.discountType == 'PERCENT'
                  ? (isEn
                      ? '${v.discount.toInt()}% off${v.maxDiscount > 0 ? ' (Max ${formatVnd(v.maxDiscount)})' : ''}'
                      : 'Giảm ${v.discount.toInt()}%${v.maxDiscount > 0 ? ' (Tối đa ${formatVnd(v.maxDiscount)})' : ''}')
                  : (isEn ? '${formatVnd(v.discount)} off' : 'Giảm ${formatVnd(v.discount)}');
              final minOrderText = v.minOrder > 0
                  ? (isEn ? ' • Orders from ${formatVnd(v.minOrder)}' : ' • Đơn từ ${formatVnd(v.minOrder)}')
                  : '';

              return Container(
                width: 270,
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: TColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TColor.primary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.gift, size: 18, color: Color(0xFFFC6011)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: TColor.primary,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  v.code,
                                  style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  v.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: TColor.primaryTextOf(context), fontSize: 12, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "$discountText$minOrderText",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 10.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: isCollected ? null : () => _showCollectVoucherModal(context, v),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCollected ? Colors.grey : TColor.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        isCollected ? context.l10n.voucherCollected : context.l10n.voucherGetCode,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  void _showCollectVoucherModal(BuildContext context, VoucherModel v) {
    final discountText = v.discountType == 'PERCENT'
        ? 'Giảm ${v.discount.toInt()}%${v.maxDiscount > 0 ? ' (Tối đa ${formatVnd(v.maxDiscount)})' : ''}'
        : 'Giảm ${formatVnd(v.discount)}';
    final minOrderText = v.minOrder > 0 ? ' • Đơn từ ${formatVnd(v.minOrder)}' : ' • Không giới hạn đơn';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(LucideIcons.gift, size: 24, color: Color(0xFFFC6011)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Thu thập Voucher",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: TColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TColor.primary.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: TColor.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            v.code,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            v.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "$discountText$minOrderText",
                      style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Mã ưu đãi này sẽ được lưu trực tiếp vào Ví Voucher của bạn và áp dụng khi thanh toán tại quán.",
                style: TextStyle(fontSize: 12, color: TColor.secondaryTextOf(context)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Hủy", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: TColor.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final res = await VoucherService.collectVoucher(v.id);
                if (!context.mounted) return;
                if (res['success'] == true) {
                  onVoucherCollected(v.id);
                  _showResultModal(
                    context,
                    isSuccess: true,
                    title: "Lưu Voucher Thành Công!",
                    message: res['message'] ?? "Đã thêm mã ${v.code} vào ví voucher của bạn.",
                  );
                } else {
                  _showResultModal(
                    context,
                    isSuccess: false,
                    title: "Thông Báo",
                    message: res['message'] ?? "Không thể lưu voucher",
                  );
                }
              },
              child: const Text("Lấy mã ngay", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showResultModal(
    BuildContext context, {
    required bool isSuccess,
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                color: isSuccess ? const Color(0xFF10B981) : Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isSuccess ? const Color(0xFF10B981) : Colors.redAccent,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: TColor.secondaryTextOf(context)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSuccess ? TColor.primary : Colors.grey,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Đóng", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
