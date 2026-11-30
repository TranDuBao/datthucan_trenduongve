import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../common/globs.dart';

class MemberPointsInfo {
  final int tongDiem;
  final int diemKhaDung;
  final int quyDoiVnd;
  final String hangThanhVien;
  final String hangLabelVi;
  final String hangLabelEn;
  final String emoji;
  final String? nextTier;
  final int pointsNeeded;
  final int progressPct;

  const MemberPointsInfo({
    required this.tongDiem,
    required this.diemKhaDung,
    required this.quyDoiVnd,
    required this.hangThanhVien,
    required this.hangLabelVi,
    required this.hangLabelEn,
    required this.emoji,
    required this.nextTier,
    required this.pointsNeeded,
    required this.progressPct,
  });

  factory MemberPointsInfo.fromJson(Map<String, dynamic> json) {
    final label = json['hangLabel'] is Map ? json['hangLabel'] as Map : {};
    final khaDung = (json['diemKhaDung'] as num?)?.toInt() ?? 0;
    return MemberPointsInfo(
      tongDiem: (json['tongDiem'] as num?)?.toInt() ?? 0,
      diemKhaDung: khaDung,
      quyDoiVnd: (json['quyDoiVnd'] as num?)?.toInt() ?? (khaDung * 10),
      hangThanhVien: json['hangThanhVien']?.toString() ?? 'DONG',
      hangLabelVi: label['vi']?.toString() ?? 'Đồng',
      hangLabelEn: label['en']?.toString() ?? 'Bronze',
      emoji: label['emoji']?.toString() ?? '🥉',
      nextTier: json['nextTier']?.toString(),
      pointsNeeded: (json['pointsNeeded'] as num?)?.toInt() ?? 0,
      progressPct: (json['progressPct'] as num?)?.toInt() ?? 0,
    );
  }
}

class MemberPointsService {
  static Future<MemberPointsInfo?> fetchMyPoints() async {
    try {
      final token = Globs.udValueString(KKey.authToken);
      if (token.isEmpty) return null;

      final url = Uri.parse('${SVKey.nodeUrl}/api/v1/member/my-points');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map && decoded['data'] is Map) {
          return MemberPointsInfo.fromJson(
            Map<String, dynamic>.from(decoded['data']),
          );
        }
      }
    } catch (e) {
      debugPrint('[MemberPointsService] fetchMyPoints error: $e');
    }
    return null;
  }
}

