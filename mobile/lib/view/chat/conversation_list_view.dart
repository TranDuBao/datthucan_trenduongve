import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../common/color_extension.dart';
import '../../common/globs.dart';
import '../../models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/skeleton/chat_skeleton.dart';
import 'store_chat_view.dart';

class ConversationListView extends StatefulWidget {
  final bool isRestaurantView;
  final bool showBackButton;

  const ConversationListView({
    super.key,
    this.isRestaurantView = false,
    this.showBackButton = true,
  });

  @override
  State<ConversationListView> createState() => _ConversationListViewState();
}

class _ConversationListViewState extends State<ConversationListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().loadConversations();
    });
  }

  String _resolveImageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final url = raw.trim();
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    return '${SVKey.mainUrl}${url.startsWith('/') ? '' : '/'}$url';
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final now = DateTime.now();
    if (local.year == now.year && local.month == now.month && local.day == now.day) {
      final hh = local.hour.toString().padLeft(2, '0');
      final mm = local.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TColor.bgOf(context),
      appBar: AppBar(
        backgroundColor: TColor.cardOf(context),
        elevation: 0,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: TColor.primaryTextOf(context)),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          widget.isRestaurantView ? 'Tin nhắn khách hàng' : 'Tin nhắn cửa hàng',
          style: TextStyle(
            color: TColor.primaryTextOf(context),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Consumer<ChatProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingConversations && provider.conversations.isEmpty) {
            return const ConversationListSkeleton();
          }

          if (provider.error != null && provider.conversations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 48, color: TColor.secondaryTextOf(context)),
                    const SizedBox(height: 12),
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: TColor.secondaryTextOf(context)),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => provider.loadConversations(),
                      style: ElevatedButton.styleFrom(backgroundColor: TColor.primary),
                      child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.conversations.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => provider.loadConversations(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 64,
                    color: TColor.secondaryTextOf(context).withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Chưa có cuộc trò chuyện nào',
                      style: TextStyle(
                        color: TColor.primaryTextOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        widget.isRestaurantView
                            ? 'Khi khách hàng nhắn tin hỏi về món ăn hoặc đơn hàng, hội thoại sẽ xuất hiện tại đây.'
                            : 'Bạn có thể nhắn tin trực tiếp với cửa hàng từ trang chi tiết quán ăn.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadConversations(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.conversations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final conv = provider.conversations[index];
                return _buildConversationTile(context, conv);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildConversationTile(BuildContext context, ConversationModel conv) {
    final title = widget.isRestaurantView
        ? (conv.khachHang?.hoTen.isNotEmpty == true ? conv.khachHang!.hoTen : 'Khách hàng #${conv.maKhachHang}')
        : (conv.cuaHang?.tenQuan.isNotEmpty == true ? conv.cuaHang!.tenQuan : 'Cửa hàng #${conv.maQuan}');

    final avatarRaw = widget.isRestaurantView ? conv.khachHang?.avatar : conv.cuaHang?.img;
    final avatarUrl = _resolveImageUrl(avatarRaw);
    final unread = conv.soTinChuaDoc;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StoreChatView(
              conversationId: conv.maCuocTroChuyen,
              maQuan: conv.maQuan,
              title: title,
              isRestaurantView: widget.isRestaurantView,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unread > 0 ? TColor.primary.withValues(alpha: 0.4) : TColor.borderOf(context),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: TColor.primary.withValues(alpha: 0.12),
              backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
              child: avatarUrl.isEmpty
                  ? Icon(
                      widget.isRestaurantView ? Icons.person_rounded : Icons.storefront_rounded,
                      color: TColor.primary,
                    )
                  : null,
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
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TColor.primaryTextOf(context),
                            fontSize: 15,
                            fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(conv.thoiGianTinCuoi),
                        style: TextStyle(
                          color: unread > 0 ? TColor.primary : TColor.secondaryTextOf(context),
                          fontSize: 12,
                          fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conv.tinNhanCuoi.isNotEmpty ? conv.tinNhanCuoi : 'Bắt đầu cuộc trò chuyện',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: unread > 0
                                ? TColor.primaryTextOf(context)
                                : TColor.secondaryTextOf(context),
                            fontSize: 13,
                            fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: TColor.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unread > 99 ? '99+' : '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

