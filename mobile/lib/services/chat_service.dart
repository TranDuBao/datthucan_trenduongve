import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../common/globs.dart';
import '../models/chat_model.dart';

class ChatService {
  static Map<String, String> _headers() {
    var token = Globs.udValueString(KKey.authToken);
    if (token.isEmpty) {
      final payload = Globs.udValue(Globs.userPayload);
      if (payload is Map) {
        token = (payload['accessToken'] ?? payload[KKey.authToken] ?? '').toString();
      }
    }
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<ConversationModel>> getConversations() async {
    try {
      final url = Uri.parse('${SVKey.mainUrl}/api/v1/chat/conversations');
      final response = await http
          .get(url, headers: _headers())
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'success' && body['data'] is List) {
          return (body['data'] as List)
              .map((e) => ConversationModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('[ChatService] getConversations error: $e');
      rethrow;
    }
  }

  static Future<int> getUnreadCount() async {
    try {
      final url = Uri.parse('${SVKey.mainUrl}/api/v1/chat/unread-count');
      final response = await http
          .get(url, headers: _headers())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'success' && body['data'] is Map) {
          return int.tryParse(body['data']['unreadCount']?.toString() ?? '0') ?? 0;
        }
      }
      return 0;
    } catch (e) {
      debugPrint('[ChatService] getUnreadCount error: $e');
      return 0;
    }
  }

  static Future<ConversationModel?> openConversation(int maQuan) async {
    try {
      final url = Uri.parse('${SVKey.mainUrl}/api/v1/chat/conversations');
      final response = await http
          .post(
            url,
            headers: _headers(),
            body: jsonEncode({'maQuan': maQuan}),
          )
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body['status'] == 'success' && body['data'] is Map) {
        return ConversationModel.fromJson(Map<String, dynamic>.from(body['data']));
      }
      throw Exception(body['message'] ?? 'Không thể mở cuộc trò chuyện');
    } catch (e) {
      debugPrint('[ChatService] openConversation error: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getMessages(
    int conversationId, {
    int page = 1,
    int limit = 40,
  }) async {
    try {
      final url = Uri.parse(
        '${SVKey.mainUrl}/api/v1/chat/conversations/$conversationId/messages?page=$page&limit=$limit',
      );
      final response = await http
          .get(url, headers: _headers())
          .timeout(const Duration(seconds: 15));

      final body = jsonDecode(response.body);
      if (response.statusCode == 200 && body['status'] == 'success' && body['data'] is Map) {
        final data = body['data'] as Map;
        final conv = data['conversation'] is Map
            ? ConversationModel.fromJson(Map<String, dynamic>.from(data['conversation']))
            : null;
        final rawList = data['messages'] is List ? data['messages'] as List : [];
        final messages = rawList
            .map((e) => ChatMessageModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return {
          'conversation': conv,
          'messages': messages,
          'hasMore': data['hasMore'] == true,
        };
      }
      throw Exception(body['message'] ?? 'Lỗi tải tin nhắn');
    } catch (e) {
      debugPrint('[ChatService] getMessages error: $e');
      rethrow;
    }
  }

  static Future<ChatMessageModel> sendMessage(
    int conversationId, {
    String? noiDung,
    List<String>? danhSachAnh,
    int? maDonHang,
    int? maDatBan,
  }) async {
    try {
      final url = Uri.parse(
        '${SVKey.mainUrl}/api/v1/chat/conversations/$conversationId/messages',
      );
      final response = await http
          .post(
            url,
            headers: _headers(),
            body: jsonEncode({
              if (noiDung != null) 'noiDung': noiDung,
              if (danhSachAnh != null && danhSachAnh.isNotEmpty) 'danhSachAnh': danhSachAnh,
              if (maDonHang != null) 'maDonHang': maDonHang,
              if (maDatBan != null) 'maDatBan': maDatBan,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final body = jsonDecode(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          body['status'] == 'success' &&
          body['data'] is Map) {
        return ChatMessageModel.fromJson(Map<String, dynamic>.from(body['data']));
      }
      throw Exception(body['message'] ?? 'Không thể gửi tin nhắn');
    } catch (e) {
      debugPrint('[ChatService] sendMessage error: $e');
      rethrow;
    }
  }

  static Future<void> markAsRead(int conversationId) async {
    try {
      final url = Uri.parse(
        '${SVKey.mainUrl}/api/v1/chat/conversations/$conversationId/read',
      );
      await http
          .patch(url, headers: _headers())
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('[ChatService] markAsRead error: $e');
    }
  }

  static Future<List<String>> getReportReasons(String type) async {
    try {
      final url = Uri.parse(
        '${SVKey.mainUrl}/api/v1/chat/report-reasons?type=$type',
      );
      final response = await http
          .get(url, headers: _headers())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['status'] == 'success' && body['data'] is List) {
          return (body['data'] as List)
              .map((e) => (e is Map ? e['noiDung']?.toString() : e?.toString()) ?? '')
              .where((s) => s.trim().isNotEmpty)
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('[ChatService] getReportReasons error: $e');
      return [];
    }
  }
}

