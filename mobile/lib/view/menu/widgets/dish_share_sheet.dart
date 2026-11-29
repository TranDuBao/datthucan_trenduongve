import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../common/color_extension.dart';
import '../../../widgets/custom_toast.dart';

Future<void> showDishShareSheet({
  required BuildContext context,
  required String dishName,
  required String priceText,
  String? storeName,
}) {
  final shareText = StringBuffer()
    ..write('Thử ngay món "$dishName" ($priceText)')
    ..write(storeName != null && storeName.trim().isNotEmpty ? ' tại $storeName' : '')
    ..write(' trên ứng dụng FoodRoute!');

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return Container(
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: TColor.borderOf(context),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: TColor.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.share_rounded, color: TColor.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chia sẻ món ăn',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: TColor.primaryTextOf(context),
                            ),
                          ),
                          Text(
                            dishName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: TColor.secondaryTextOf(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: TColor.textfieldOf(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    shareText.toString(),
                    style: TextStyle(fontSize: 13.5, color: TColor.primaryTextOf(context)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: shareText.toString()));
                      if (!sheetCtx.mounted) return;
                      Navigator.pop(sheetCtx);
                      CustomToast.showSuccess(context, 'Đã sao chép thông tin món để chia sẻ!');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColor.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 18),
                    label: const Text(
                      'Sao chép nội dung chia sẻ',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

