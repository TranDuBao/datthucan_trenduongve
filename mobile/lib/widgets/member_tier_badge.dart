import 'package:flutter/material.dart';
import '../common/color_extension.dart';
import '../services/member_points_service.dart';
import 'skeleton/skeleton_box.dart';
import 'skeleton/skeleton_shimmer.dart';

class _TierStyle {
  final Color bg;
  final Color border;
  final Color text;
  final Color bar;

  const _TierStyle({
    required this.bg,
    required this.border,
    required this.text,
    required this.bar,
  });
}

_TierStyle _styleForTier(String tier) {
  switch (tier.toUpperCase()) {
    case 'KIM_CUONG':
      return const _TierStyle(
        bg: Color(0xFFE0F2FE),
        border: Color(0xFF38BDF8),
        text: Color(0xFF0369A1),
        bar: Color(0xFF0284C7),
      );
    case 'VANG':
      return const _TierStyle(
        bg: Color(0xFFFEF9C3),
        border: Color(0xFFFACC15),
        text: Color(0xFFA16207),
        bar: Color(0xFFEAB308),
      );
    case 'BAC':
      return const _TierStyle(
        bg: Color(0xFFF1F5F9),
        border: Color(0xFF94A3B8),
        text: Color(0xFF334155),
        bar: Color(0xFF64748B),
      );
    case 'DONG':
    default:
      return const _TierStyle(
        bg: Color(0xFFFFEDD5),
        border: Color(0xFFFB923C),
        text: Color(0xFF9A3412),
        bar: Color(0xFFEA580C),
      );
  }
}

String _nextTierName(String? nextTier, bool isVi) {
  switch (nextTier?.toUpperCase()) {
    case 'BAC':
      return isVi ? 'Bạc' : 'Silver';
    case 'VANG':
      return isVi ? 'Vàng' : 'Gold';
    case 'KIM_CUONG':
      return isVi ? 'Kim Cương' : 'Diamond';
    default:
      return '';
  }
}

class MemberTierBadge extends StatelessWidget {
  final MemberPointsInfo? info;
  final bool isLoading;
  final bool isVi;

  const MemberTierBadge({
    super.key,
    required this.info,
    required this.isLoading,
    required this.isVi,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SkeletonShimmer(
        child: SkeletonBox(width: 108, height: 24, borderRadius: 12),
      );
    }

    final data = info;
    if (data == null) return const SizedBox.shrink();

    final style = _styleForTier(data.hangThanhVien);
    final label = isVi
        ? 'Hạng ${data.hangLabelVi}'
        : '${data.hangLabelEn} Member';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: style.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data.emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: style.text,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class MemberTierProgressCard extends StatelessWidget {
  final MemberPointsInfo? info;
  final bool isLoading;
  final bool isVi;

  const MemberTierProgressCard({
    super.key,
    required this.info,
    required this.isLoading,
    required this.isVi,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: TColor.cardOf(context),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: TColor.borderOf(context), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const SkeletonShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SkeletonBox(width: 120, height: 14, borderRadius: 6),
                  SkeletonBox(width: 70, height: 14, borderRadius: 6),
                ],
              ),
              SizedBox(height: 12),
              SkeletonBox(width: double.infinity, height: 8, borderRadius: 4),
              SizedBox(height: 12),
              SkeletonBox(width: double.infinity, height: 32, borderRadius: 10),
            ],
          ),
        ),
      );
    }

    final data = info;
    if (data == null) return const SizedBox.shrink();

    final style = _styleForTier(data.hangThanhVien);
    final tierLabel = isVi ? data.hangLabelVi : data.hangLabelEn;
    final nextName = _nextTierName(data.nextTier, isVi);
    final progress = (data.progressPct.clamp(0, 100)) / 100.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TColor.cardOf(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: TColor.borderOf(context), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(data.emoji, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    isVi ? 'Thành viên $tierLabel' : '$tierLabel Member',
                    style: TextStyle(
                      color: TColor.primaryTextOf(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                isVi ? '${data.tongDiem} điểm' : '${data.tongDiem} pts',
                style: TextStyle(
                  color: style.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: style.bg,
              valueColor: AlwaysStoppedAnimation<Color>(style.bar),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.nextTier != null && data.pointsNeeded > 0
                ? (isVi
                    ? 'Cần thêm ${data.pointsNeeded} điểm để lên hạng $nextName'
                    : '${data.pointsNeeded} more pts to reach $nextName')
                : (isVi
                    ? 'Bạn đang ở hạng thành viên cao nhất!'
                    : 'You have reached the highest tier!'),
            style: TextStyle(
              color: TColor.secondaryTextOf(context),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: style.bg.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isVi ? 'Điểm đổi thưởng khả dụng' : 'Spendable points',
                  style: TextStyle(
                    color: style.text,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  isVi
                      ? '${data.diemKhaDung} điểm (≈ ${data.quyDoiVnd}đ)'
                      : '${data.diemKhaDung} pts (≈ ${data.quyDoiVnd}đ)',
                  style: TextStyle(
                    color: style.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
