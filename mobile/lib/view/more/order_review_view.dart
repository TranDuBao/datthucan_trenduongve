import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../common/color_extension.dart';
import '../../common/globs.dart';
import '../../models/review_model.dart';
import '../../services/order_service.dart';
import '../../services/review_service.dart';
import '../menu/item_details_view.dart';

class OrderReviewView extends StatefulWidget {
  final OrderServiceModel order;
  final ReviewModel? existingReview;

  const OrderReviewView({
    super.key,
    required this.order,
    this.existingReview,
  });

  @override
  State<OrderReviewView> createState() => _OrderReviewViewState();
}

class _OrderReviewViewState extends State<OrderReviewView> {
  int _selectedRating = 5;
  late TextEditingController _commentCtrl;
  bool _isLoadingCheck = true;
  bool _isSubmitting = false;
  bool _isUploadingImage = false;
  String? _uploadedImageUrl;
  ReviewModel? _existingReview;
  bool _canEdit = true;
  String? _editRestrictionReason;

  final Map<int, int> _dishRatings = {};
  final Map<int, TextEditingController> _dishCommentCtrls = {};

  @override
  void initState() {
    super.initState();
    _commentCtrl = TextEditingController();
    _existingReview = widget.existingReview;

    // Initialize dish rating controllers
    for (var item in widget.order.items) {
      final dishId = item['maMonAn'] ?? item['foodId'] ?? item['id'];
      if (dishId != null) {
        _dishRatings[dishId] = 5;
        _dishCommentCtrls[dishId] = TextEditingController();
      }
    }

    _loadExistingReview();
  }

  Future<void> _loadExistingReview() async {
    if (_existingReview == null) {
      final rev = await ReviewService.getReviewByOrder(widget.order.orderId);
      if (mounted) {
        setState(() {
          _existingReview = rev;
        });
      }
    }

    if (_existingReview != null) {
      _selectedRating = _existingReview!.rating;
      _commentCtrl.text = _existingReview!.comment ?? '';
      _uploadedImageUrl = _existingReview!.image;

      if (_existingReview!.isEdited) {
        _canEdit = false;
        _editRestrictionReason = "EDITED_ONCE";
      } else if (_existingReview!.createdAt.isNotEmpty) {
        try {
          final dt = DateTime.parse(_existingReview!.createdAt);
          if (DateTime.now().difference(dt).inHours >= 24) {
            _canEdit = false;
            _editRestrictionReason = "EXPIRED_24H";
          }
        } catch (_) {}
      }
    }

    if (mounted) {
      setState(() {
        _isLoadingCheck = false;
      });
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    for (var ctrl in _dishCommentCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    if (!_canEdit || _isUploadingImage) return;

    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (image == null) return;

      setState(() {
        _isUploadingImage = true;
      });

      final bytes = await image.readAsBytes();
      String mimeType = 'jpeg';
      final lowerName = image.name.toLowerCase();
      if (lowerName.endsWith('.png')) {
        mimeType = 'png';
      } else if (lowerName.endsWith('.webp')) {
        mimeType = 'webp';
      }
      final base64Str = 'data:image/$mimeType;base64,${base64Encode(bytes)}';

      final uploadedUrl = await ReviewService.uploadImageBase64(base64Str);

      if (mounted) {
        setState(() {
          _isUploadingImage = false;
          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            _uploadedImageUrl = uploadedUrl;
          } else {
            final isEn = Localizations.localeOf(context).languageCode == 'en';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isEn
                      ? 'Could not upload image. Please try again!'
                      : 'Không thể tải hình ảnh lên server. Vui lòng thử lại!',
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? const Color(0xFF1B1E28) : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFECFDF5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _existingReview != null
                      ? (isEn ? "Updated successfully!" : "Cập nhật thành công!")
                      : (isEn ? "Review submitted!" : "Đánh giá thành công!"),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF101828),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isEn
                      ? "Thank you for your feedback. Your review helps the restaurant improve its service!"
                      : "Cảm ơn bạn đã gửi ý kiến đánh giá. Ý kiến của bạn giúp nhà hàng cải thiện chất lượng tốt hơn!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? const Color(0xFF98A2B3) : const Color(0xFF667085),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (idx) {
                    return Icon(
                      idx < _selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: const Color(0xFFFFB800),
                      size: 24,
                    );
                  }),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context, true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFC6011),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      isEn ? "Got it & Done" : "Đã hiểu & Hoàn tất",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting || !_canEdit) return;

    setState(() {
      _isSubmitting = true;
    });

    Map<String, dynamic> res;
    if (_existingReview != null) {
      // Update
      res = await ReviewService.updateReview(
        reviewId: _existingReview!.id,
        rating: _selectedRating,
        comment: _commentCtrl.text,
        image: _uploadedImageUrl,
      );
    } else {
      // Create new
      final List<Map<String, dynamic>> dishRatingsList = [];
      _dishRatings.forEach((dishId, rating) {
        dishRatingsList.add({
          'dishId': dishId,
          'rating': rating,
          'comment': _dishCommentCtrls[dishId]?.text,
        });
      });

      res = await ReviewService.submitReview(
        orderId: widget.order.orderId,
        rating: _selectedRating,
        comment: _commentCtrl.text,
        image: _uploadedImageUrl,
        dishRatings: dishRatingsList,
      );
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (res['success'] == true) {
      _showSuccessDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message'] ?? 'Đã có lỗi xảy ra'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getRatingText(int rating, bool isEn) {
    switch (rating) {
      case 1:
        return isEn ? "1 star - Very poor" : "1 sao - Rất tệ";
      case 2:
        return isEn ? "2 stars - Unsatisfied" : "2 sao - Không hài lòng";
      case 3:
        return isEn ? "3 stars - Average" : "3 sao - Bình thường";
      case 4:
        return isEn ? "4 stars - Very good" : "4 sao - Rất ngon";
      case 5:
        return isEn ? "5 stars - Excellent!" : "5 sao - Xuất sắc!";
      default:
        return isEn ? "5 stars - Excellent!" : "5 sao - Xuất sắc!";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEn = Localizations.localeOf(context).languageCode == 'en';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF12141C) : const Color(0xFFF7F7F9),
      appBar: AppBar(
        title: Text(
          _existingReview != null
              ? (isEn ? "Edit review" : "Chỉnh sửa đánh giá")
              : (isEn ? "Order review" : "Đánh giá đơn hàng"),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: _isLoadingCheck
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Summary Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B1E28) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: TColor.borderOf(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "#DH${widget.order.orderId}",
                              style: const TextStyle(
                                color: Color(0xFFFC6011),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "${widget.order.totalAmount.toStringAsFixed(0)}đ",
                              style: TextStyle(
                                color: isDark ? Colors.white : const Color(0xFF101828),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.order.restaurantName,
                          style: TextStyle(
                            color: isDark ? Colors.white : const Color(0xFF344054),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (!_canEdit && _editRestrictionReason != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, color: Colors.amber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _editRestrictionReason == "EDITED_ONCE"
                                  ? (isEn ? "This review has already been edited once." : "Đánh giá này đã được chỉnh sửa 1 lần.")
                                  : _editRestrictionReason == "EXPIRED_24H"
                                      ? (isEn ? "Over 24 hours since submitting this review." : "Đã quá 24 giờ kể từ khi gửi đánh giá.")
                                      : _editRestrictionReason!,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Overall Rating Picker
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B1E28) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: TColor.borderOf(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            isEn ? "How was the restaurant quality?" : "Chất lượng quán như thế nào?",
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final star = index + 1;
                            return IconButton(
                              onPressed: _canEdit
                                  ? () {
                                      setState(() {
                                        _selectedRating = star;
                                      });
                                    }
                                  : null,
                              iconSize: 36,
                              icon: Icon(
                                star <= _selectedRating ? Icons.star_rounded : Icons.star_border_rounded,
                                color: const Color(0xFFFFB800),
                              ),
                            );
                          }),
                        ),
                        Center(
                          child: Text(
                            _getRatingText(_selectedRating, isEn),
                            style: const TextStyle(
                              color: Color(0xFFFC6011),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _commentCtrl,
                          enabled: _canEdit,
                          maxLines: 4,
                          maxLength: 500,
                          decoration: InputDecoration(
                            hintText: isEn
                                ? "Share your thoughts on the food taste and service..."
                                : "Hãy chia sẻ cảm nhận của bạn về hương vị, thái độ phục vụ...",
                            hintStyle: TextStyle(
                              color: isDark ? const Color(0xFF707688) : const Color(0xFF98A2B3),
                              fontSize: 13,
                            ),
                            filled: true,
                            fillColor: isDark ? const Color(0xFF12141C) : const Color(0xFFF7F7F9),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: TColor.borderOf(context)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: TColor.borderOf(context)),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Image Attachment Picker Section
                        if (_uploadedImageUrl != null && _uploadedImageUrl!.isNotEmpty) ...[
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  SVKey.formatImageUrl(_uploadedImageUrl!),
                                  width: double.infinity,
                                  height: 160,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    height: 120,
                                    color: Colors.grey.withOpacity(0.2),
                                    child: const Center(child: Icon(Icons.image_not_supported)),
                                  ),
                                ),
                              ),
                              if (_canEdit)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _uploadedImageUrl = null;
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ] else if (_canEdit) ...[
                          OutlinedButton.icon(
                            onPressed: _isUploadingImage ? null : _pickAndUploadImage,
                            icon: _isUploadingImage
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.add_a_photo_rounded, color: Color(0xFFFC6011), size: 18),
                            label: Text(
                              _isUploadingImage
                                  ? (isEn ? "Uploading image..." : "Đang tải ảnh...")
                                  : (isEn ? "Attach food photo" : "Đính kèm hình ảnh món ăn"),
                              style: const TextStyle(
                                color: Color(0xFFFC6011),
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFFC6011)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Per-dish Rating section
                  if (widget.order.items.isNotEmpty && _existingReview == null) ...[
                    const SizedBox(height: 20),
                    Text(
                      isEn ? "Rate individual dishes" : "Đánh giá chi tiết từng món",
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    ...widget.order.items.map((item) {
                      final dishId = item['maMonAn'] ?? item['foodId'] ?? item['id'];
                      final dishName = item['tenMonAn'] ?? item['foodName'] ?? 'Món ăn';
                      if (dishId == null) return const SizedBox();

                      final rating = _dishRatings[dishId] ?? 5;
                      final ctrl = _dishCommentCtrls[dishId];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1B1E28) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: TColor.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    dishName,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    final itemObj = {
                                      "maMonAn": dishId,
                                      "tenMonAn": dishName,
                                      "name": dishName,
                                      "giaMonAn": item['gia'] ?? item['price'] ?? 65000,
                                      "price": item['gia'] ?? item['price'] ?? 65000,
                                      "hinhAnh": item['hinhAnh'] ?? item['image'] ?? '',
                                      "image": item['hinhAnh'] ?? item['image'] ?? '',
                                      "maQuan": item['maQuan'] ?? item['restaurantId'] ?? 1,
                                      "restaurantId": item['maQuan'] ?? item['restaurantId'] ?? 1,
                                      "tenQuan": widget.order.restaurantName,
                                      "trangThaiMon": "DANG_BAN",
                                      "soLuongMon": 99,
                                    };
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ItemDetailsView(itemObj: itemObj),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF4EE),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFFFE5D6)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          isEn ? "View item" : "Đi đến sản phẩm",
                                          style: const TextStyle(
                                            color: Color(0xFFFC6011),
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFFC6011), size: 9),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: List.generate(5, (idx) {
                                final star = idx + 1;
                                return IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _dishRatings[dishId] = star;
                                    });
                                  },
                                  iconSize: 26,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  icon: Icon(
                                    star <= rating ? Icons.star_rounded : Icons.star_border_rounded,
                                    color: const Color(0xFFFFB800),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 6),
                            if (ctrl != null)
                              TextField(
                                controller: ctrl,
                                maxLines: 1,
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  hintText: isEn
                                      ? "Comment on $dishName (optional)"
                                      : "Nhận xét về món $dishName (tùy chọn)",
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF12141C) : const Color(0xFFF7F7F9),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide(color: TColor.borderOf(context)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 30),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (_canEdit && !_isSubmitting) ? _handleSubmit : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFC6011),
                        disabledBackgroundColor: Colors.grey,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : Text(
                              _existingReview != null
                                  ? (isEn ? "Save changes" : "Lưu thay đổi")
                                  : (isEn ? "Submit review" : "Gửi đánh giá"),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
