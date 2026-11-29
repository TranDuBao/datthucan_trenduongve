import 'package:flutter/material.dart';
import '../../../common/color_extension.dart';
import '../../../model/support_model.dart';
import '../../../models/chat_model.dart';
import '../../../services/chat_service.dart';
import '../../../services/support_service.dart';
import '../../../widgets/skeleton/skeleton_box.dart';
import '../../../widgets/skeleton/skeleton_shimmer.dart';

Future<void> showChatReportSheet({
  required BuildContext context,
  required int conversationId,
  required int maQuan,
  required String title,
  required String mode, // 'report' | 'complaint'
  ChatMessageModel? targetMessage,
  int? orderId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ChatReportSheetContent(
      conversationId: conversationId,
      maQuan: maQuan,
      title: title,
      mode: mode,
      targetMessage: targetMessage,
      orderId: orderId,
    ),
  );
}

class _ChatReportSheetContent extends StatefulWidget {
  final int conversationId;
  final int maQuan;
  final String title;
  final String mode;
  final ChatMessageModel? targetMessage;
  final int? orderId;

  const _ChatReportSheetContent({
    required this.conversationId,
    required this.maQuan,
    required this.title,
    required this.mode,
    this.targetMessage,
    this.orderId,
  });

  @override
  State<_ChatReportSheetContent> createState() => _ChatReportSheetContentState();
}

class _ChatReportSheetContentState extends State<_ChatReportSheetContent> {
  final TextEditingController _noteController = TextEditingController();
  List<String> _reasons = [];
  String? _selectedReason;
  bool _isLoadingReasons = true;
  bool _isSubmitting = false;

  bool get _isComplaint => widget.mode == 'complaint';

  @override
  void initState() {
    super.initState();
    _loadReasons();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadReasons() async {
    final type = _isComplaint ? 'COMPLAINT' : 'REPORT';
    final list = await ChatService.getReportReasons(type);
    if (!mounted) return;
    setState(() {
      _reasons = list;
      _selectedReason = list.isNotEmpty ? list.first : null;
      _isLoadingReasons = false;
    });
  }

  Future<void> _submit() async {
    final note = _noteController.text.trim();
    if (_selectedReason == null && note.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn lý do hoặc nhập nội dung chi tiết.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final msgSnippet = widget.targetMessage != null
        ? '\n- Tin nhắn #${widget.targetMessage!.maTinNhan}: "${widget.targetMessage!.noiDung}"'
        : '';
    final fullDesc = StringBuffer();
    if (_selectedReason != null) {
      fullDesc.writeln('Lý do: $_selectedReason');
    }
    fullDesc
      ..writeln('- Cuộc trò chuyện #${widget.conversationId} (${widget.title}, Quán #${widget.maQuan})')
      ..write(msgSnippet);
    if (note.isNotEmpty) {
      fullDesc.writeln('\n- Chi tiết bổ sung: $note');
    }

    final ticket = await SupportService.createTicket(
      CreateTicketRequest(
        loaiSuCo: _isComplaint ? 'Khiếu nại đơn hàng / Cửa hàng' : 'Báo cáo / Tố cáo tin nhắn',
        tieuDe: _isComplaint
            ? '[Khiếu nại] ${widget.title}'
            : '[Tố cáo chat #${widget.conversationId}] ${widget.title}',
        moTa: fullDesc.toString().trim(),
        maDonHang: widget.orderId,
      ),
    );

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: ticket != null ? const Color(0xFF10B981) : Colors.redAccent,
        content: Text(
          ticket != null
              ? 'Đã gửi yêu cầu (#${ticket.maPhieu}) đến Admin xử lý ngay.'
              : 'Không thể gửi yêu cầu. Vui lòng thử lại.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = TColor.cardOf(context);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            10,
            20,
            MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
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
                      child: Icon(
                        _isComplaint ? Icons.support_agent_rounded : Icons.flag_rounded,
                        color: TColor.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isComplaint ? 'Gửi khiếu nại đến Admin' : 'Báo cáo / Tố cáo vi phạm',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: TColor.primaryTextOf(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Chuyển trực tiếp đến Admin xử lý ngay lập tức',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: TColor.secondaryTextOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: TColor.secondaryTextOf(context)),
                    ),
                  ],
                ),
                if (widget.targetMessage != null && widget.targetMessage!.noiDung.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: TColor.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border(left: BorderSide(color: TColor.primary, width: 3)),
                    ),
                    child: Text(
                      '"${widget.targetMessage!.noiDung}"',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: TColor.primaryTextOf(context),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (_isLoadingReasons)
                  SkeletonShimmer(
                    child: Column(
                      children: List.generate(
                        3,
                        (_) => const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: SkeletonBox(width: double.infinity, height: 46, borderRadius: 12),
                        ),
                      ),
                    ),
                  )
                else if (_reasons.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: TColor.textfieldOf(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Vui lòng nhập nội dung chi tiết vấn đề bạn gặp phải bên dưới để Admin hỗ trợ.',
                      style: TextStyle(fontSize: 13, color: TColor.secondaryTextOf(context)),
                    ),
                  )
                else
                  Column(
                    children: _reasons.map((reason) {
                      final isSelected = _selectedReason == reason;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () => setState(() => _selectedReason = reason),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? TColor.primary.withValues(alpha: isDark ? 0.16 : 0.08)
                                  : TColor.textfieldOf(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? TColor.primary : Colors.transparent,
                                width: 1.3,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    reason,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                      color: TColor.primaryTextOf(context),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  size: 20,
                                  color: isSelected
                                      ? TColor.primary
                                      : TColor.secondaryTextOf(context).withValues(alpha: 0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  minLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Mô tả thêm chi tiết (không bắt buộc)...',
                    hintStyle: TextStyle(color: TColor.secondaryTextOf(context), fontSize: 13.5),
                    filled: true,
                    fillColor: TColor.textfieldOf(context),
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TColor.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text(
                            'Gửi đến Admin ngay',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

