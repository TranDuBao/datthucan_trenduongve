import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../common/color_extension.dart';
import '../../common/globs.dart';
import '../../models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../../services/upload_service.dart';
import '../../widgets/skeleton/chat_skeleton.dart';
import 'widgets/chat_report_sheet.dart';

class StoreChatView extends StatefulWidget {
  final int conversationId;
  final int maQuan;
  final String title;
  final bool isRestaurantView;
  final int? initialOrderId;
  final int? initialReservationId;

  const StoreChatView({
    super.key,
    required this.conversationId,
    required this.maQuan,
    required this.title,
    this.isRestaurantView = false,
    this.initialOrderId,
    this.initialReservationId,
  });

  @override
  State<StoreChatView> createState() => _StoreChatViewState();
}

class _StoreChatViewState extends State<StoreChatView> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<String> _pendingImages = [];
  bool _isUploadingImage = false;
  int? _attachedOrderId;
  int? _attachedReservationId;
  ChatProvider? _chatProvider;

  @override
  void initState() {
    super.initState();
    _attachedOrderId = widget.initialOrderId;
    _attachedReservationId = widget.initialReservationId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _chatProvider = context.read<ChatProvider>();
      _chatProvider!.enterConversation(widget.conversationId);
      _chatProvider!.loadMessages(widget.conversationId);
      _chatProvider!.markAsRead(widget.conversationId);
    });
  }

  @override
  void dispose() {
    _chatProvider?.leaveConversation(widget.conversationId);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _resolveImageUrl(String raw) {
    final url = raw.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${SVKey.mainUrl}${url.startsWith('/') ? '' : '/'}$url';
  }

  String _formatMsgTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _pickAndUploadImage() async {
    if (_pendingImages.length >= 4 || _isUploadingImage) return;
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1280,
      );
      if (file == null) return;

      setState(() => _isUploadingImage = true);
      final bytes = await File(file.path).readAsBytes();
      final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      final uploadedUrl = await UploadService.uploadImageBase64(base64Str);
      if (uploadedUrl != null && mounted) {
        setState(() {
          _pendingImages.add(uploadedUrl);
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải ảnh lên. Vui lòng thử lại.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi chọn ảnh: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _handleSend(ChatProvider provider) async {
    final text = _textController.text.trim();
    if (text.isEmpty && _pendingImages.isEmpty) return;

    final imagesToSend = List<String>.from(_pendingImages);
    final orderId = _attachedOrderId;
    final reservationId = _attachedReservationId;

    _textController.clear();
    setState(() {
      _pendingImages.clear();
      _attachedOrderId = null;
      _attachedReservationId = null;
    });

    final ok = await provider.sendMessage(
      widget.conversationId,
      noiDung: text,
      danhSachAnh: imagesToSend,
      maDonHang: orderId,
      maDatBan: reservationId,
    );

    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Gửi tin nhắn thất bại')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.bgOf(context),
      appBar: AppBar(
        backgroundColor: TColor.cardOf(context),
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: TColor.primaryTextOf(context)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: TColor.primaryTextOf(context),
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            color: TColor.cardOf(context),
            surfaceTintColor: Colors.transparent,
            elevation: 6,
            icon: Icon(Icons.more_vert_rounded, color: TColor.primaryTextOf(context)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: TColor.borderOf(context)),
            ),
            onSelected: (value) {
              if (value == 'report' || value == 'complaint') {
                showChatReportSheet(
                  context: context,
                  conversationId: widget.conversationId,
                  maQuan: widget.maQuan,
                  title: widget.title,
                  mode: value,
                  orderId: _attachedOrderId ?? widget.initialOrderId,
                );
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'report',
                child: Row(
                  children: [
                    Icon(Icons.flag_outlined, color: TColor.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Báo cáo / Tố cáo vi phạm',
                      style: TextStyle(color: TColor.primaryTextOf(context), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'complaint',
                child: Row(
                  children: [
                    Icon(Icons.support_agent_rounded, color: TColor.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      'Khiếu nại gửi Admin',
                      style: TextStyle(color: TColor.primaryTextOf(context), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, provider, _) {
          final conv = provider.conversationById(widget.conversationId);
          final messages = provider.messagesFor(widget.conversationId);
          final isReadOnly = conv?.isReadOnly == true;

          return Column(
            children: [
              if (isReadOnly)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: Colors.orange.withValues(alpha: 0.14),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 18, color: Colors.orange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cửa hàng đã ngưng kinh doanh — chỉ xem lịch sử trò chuyện.',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: provider.isLoadingMessages && messages.isEmpty
                    ? const ChatMessageSkeleton()
                    : messages.isEmpty
                        ? Center(
                            child: Text(
                              'Hãy gửi tin nhắn đầu tiên để bắt đầu trao đổi.',
                              style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 14),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            reverse: true,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              // reverse: true renders index 0 at bottom
                              final msg = messages[messages.length - 1 - index];
                              return _buildMessageBubble(context, msg);
                            },
                          ),
              ),
              if (!isReadOnly) _buildInputSection(context, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessageModel msg) {
    final isMine = widget.isRestaurantView
        ? msg.vaiTroGui == 'RESTAURANT'
        : msg.vaiTroGui == 'CUSTOMER';

    final bubbleColor = isMine ? TColor.primary : TColor.cardOf(context);
    final textColor = isMine ? Colors.white : TColor.primaryTextOf(context);

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isMine
            ? null
            : () => showChatReportSheet(
                  context: context,
                  conversationId: widget.conversationId,
                  maQuan: widget.maQuan,
                  title: widget.title,
                  mode: 'report',
                  targetMessage: msg,
                  orderId: _attachedOrderId ?? widget.initialOrderId,
                ),
        child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.76),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMine ? 16 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 16),
          ),
          border: isMine ? null : Border.all(color: TColor.borderOf(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.donHang != null)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMine
                      ? Colors.white.withValues(alpha: 0.16)
                      : TColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long_rounded, size: 15, color: textColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Đơn #${msg.donHang!.maDonHang} • ${msg.donHang!.trangThai}',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (msg.datBan != null)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMine
                      ? Colors.white.withValues(alpha: 0.16)
                      : TColor.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.table_restaurant_rounded, size: 15, color: textColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Đặt bàn #${msg.datBan!.maDatBan} • ${msg.datBan!.soNguoi} người',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (msg.danhSachAnh.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: msg.noiDung.isNotEmpty ? 6 : 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: msg.danhSachAnh.map((img) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        _resolveImageUrl(img),
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 150,
                          height: 100,
                          color: Colors.black12,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            if (msg.noiDung.isNotEmpty)
              Text(
                msg.noiDung,
                style: TextStyle(color: textColor, fontSize: 14.5, height: 1.35),
              ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatMsgTime(msg.ngayTao),
                  style: TextStyle(
                    color: isMine
                        ? Colors.white.withValues(alpha: 0.78)
                        : TColor.secondaryTextOf(context),
                    fontSize: 10.5,
                  ),
                ),
                if (isMine) ...[
                  const SizedBox(width: 6),
                  Icon(
                    msg.daXem ? Icons.done_all_rounded : Icons.done_rounded,
                    size: 13,
                    color: msg.daXem ? Colors.lightBlueAccent : Colors.white.withValues(alpha: 0.8),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    msg.daXem ? 'Đã xem' : 'Đã gửi',
                    style: TextStyle(
                      color: msg.daXem ? Colors.lightBlueAccent : Colors.white.withValues(alpha: 0.8),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildInputSection(BuildContext context, ChatProvider provider) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          border: Border(top: BorderSide(color: TColor.borderOf(context))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_attachedOrderId != null || _attachedReservationId != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: TColor.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _attachedOrderId != null
                          ? Icons.receipt_long_rounded
                          : Icons.table_restaurant_rounded,
                      size: 16,
                      color: TColor.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _attachedOrderId != null
                          ? 'Đính kèm Đơn #$_attachedOrderId'
                          : 'Đính kèm Đặt bàn #$_attachedReservationId',
                      style: TextStyle(
                        color: TColor.primary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() {
                        _attachedOrderId = null;
                        _attachedReservationId = null;
                      }),
                      child: Icon(Icons.close_rounded, size: 16, color: TColor.primary),
                    ),
                  ],
                ),
              ),
            if (_pendingImages.isNotEmpty)
              SizedBox(
                height: 68,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _pendingImages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            _resolveImageUrl(_pendingImages[idx]),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => setState(() => _pendingImages.removeAt(idx)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            Row(
              children: [
                IconButton(
                  onPressed: _isUploadingImage ? null : _pickAndUploadImage,
                  icon: _isUploadingImage
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.image_outlined, color: TColor.primary),
                ),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: 4,
                    minLines: 1,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _handleSend(provider),
                    decoration: InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      hintStyle: TextStyle(color: TColor.secondaryTextOf(context)),
                      filled: true,
                      fillColor: TColor.textfieldOf(context),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: provider.isSending ? null : () => _handleSend(provider),
                  icon: provider.isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.send_rounded, color: TColor.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

