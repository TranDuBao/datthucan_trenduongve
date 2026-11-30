import 'package:flutter/material.dart';
import '../../../common/color_extension.dart';
import '../../../model/legal_document_model.dart';
import '../../../services/store_registration_service.dart';
import '../../../widgets/skeleton/skeleton_box.dart';
import '../../../widgets/skeleton/skeleton_shimmer.dart';

Future<void> showSignUpLegalSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _SignUpLegalSheetContent(),
  );
}

class _SignUpLegalSheetContent extends StatefulWidget {
  const _SignUpLegalSheetContent();

  @override
  State<_SignUpLegalSheetContent> createState() => _SignUpLegalSheetContentState();
}

class _SignUpLegalSheetContentState extends State<_SignUpLegalSheetContent> {
  ActiveLegalDocumentsResponse? _docs;
  bool _isLoading = true;
  int _selectedTab = 0; // 0: Terms, 1: Privacy

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  Future<void> _loadDocs() async {
    setState(() => _isLoading = true);
    final res = await StoreRegistrationService.fetchActiveLegalDocuments();
    if (!mounted) return;
    setState(() {
      _docs = res;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeDoc = _selectedTab == 0 ? _docs?.dieuKhoan : _docs?.chinhSach;
    final cardBg = TColor.cardOf(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollCtrl) {
        return Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10, bottom: 14),
                  decoration: BoxDecoration(
                    color: TColor.borderOf(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: TColor.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(Icons.policy_outlined, color: TColor.primary, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Điều khoản & Chính sách',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: TColor.primaryTextOf(context),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.close_rounded, color: TColor.secondaryTextOf(context)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      _buildTabChip(0, 'Điều khoản dịch vụ'),
                      const SizedBox(width: 10),
                      _buildTabChip(1, 'Chính sách bảo mật'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _isLoading
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SkeletonShimmer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                SkeletonBox(width: 220, height: 18, borderRadius: 6),
                                SizedBox(height: 14),
                                SkeletonBox(width: double.infinity, height: 14, borderRadius: 6),
                                SizedBox(height: 8),
                                SkeletonBox(width: double.infinity, height: 14, borderRadius: 6),
                                SizedBox(height: 8),
                                SkeletonBox(width: 260, height: 14, borderRadius: 6),
                              ],
                            ),
                          ),
                        )
                      : activeDoc == null || activeDoc.noiDung.trim().isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.description_outlined,
                                      size: 46,
                                      color: TColor.secondaryTextOf(context).withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Hiện chưa có văn bản hiệu lực cho mục này.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: TColor.secondaryTextOf(context),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    TextButton(
                                      onPressed: _loadDocs,
                                      child: Text('Tải lại', style: TextStyle(color: TColor.primary)),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              controller: scrollCtrl,
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    activeDoc.tieuDe,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: TColor.primaryTextOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Phiên bản v${activeDoc.soPhienBan}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: TColor.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    activeDoc.noiDung,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      height: 1.55,
                                      color: TColor.primaryTextOf(context),
                                    ),
                                  ),
                                ],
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

  Widget _buildTabChip(int index, String label) {
    final selected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? TColor.primary : TColor.textfieldOf(context),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : TColor.secondaryTextOf(context),
            ),
          ),
        ),
      ),
    );
  }
}

