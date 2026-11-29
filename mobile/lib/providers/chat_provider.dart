import 'package:flutter/foundation.dart';
import '../common/globs.dart';
import '../common/locator.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';
import '../services/socket_service.dart';

class ChatProvider extends ChangeNotifier {
  final List<ConversationModel> _conversations = [];
  final Map<int, List<ChatMessageModel>> _messagesByConv = {};
  final Map<int, bool> _hasMoreByConv = {};

  int _totalUnread = 0;
  bool _isLoadingConversations = false;
  bool _isLoadingMessages = false;
  bool _isSending = false;
  String? _error;
  int? _activeConversationId;

  List<ConversationModel> get conversations => List.unmodifiable(_conversations);
  int get totalUnread => _totalUnread;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMessages => _isLoadingMessages;
  bool get isSending => _isSending;
  String? get error => _error;
  int? get activeConversationId => _activeConversationId;

  List<ChatMessageModel> messagesFor(int conversationId) {
    return _messagesByConv[conversationId] ?? const [];
  }

  bool hasMoreFor(int conversationId) {
    return _hasMoreByConv[conversationId] ?? false;
  }

  ConversationModel? conversationById(int conversationId) {
    final idx = _conversations.indexWhere((c) => c.maCuocTroChuyen == conversationId);
    return idx != -1 ? _conversations[idx] : null;
  }

  bool get _isRestaurantRole {
    final payload = Globs.udValue(Globs.userPayload);
    if (payload is Map) {
      final role = (payload['vaiTro'] ?? payload['role'] ?? '').toString().toUpperCase();
      return role == 'CUA_HANG' || role == 'CUAN_HANG' || role == 'RESTAURANT';
    }
    return false;
  }

  ChatProvider() {
    startListening();
  }

  void startListening() {
    try {
      final socketService = locator<SocketService>();
      socketService.subscribe('chat:message_new', _onChatMessageNew);
      socketService.subscribe('chat:read', _onChatRead);
      socketService.subscribe('chat:conversation_updated', _onConversationUpdated);
      socketService.onReconnect(_onSocketReconnect);
    } catch (e) {
      debugPrint('[ChatProvider] startListening error: $e');
    }
  }

  void _onSocketReconnect() {
    loadConversations(silent: true);
    if (_activeConversationId != null) {
      locator<SocketService>().joinChatRoom(_activeConversationId!);
      loadMessages(_activeConversationId!, silent: true);
    }
  }

  void _onChatMessageNew(dynamic data) {
    if (data is! Map) return;
    final convId = int.tryParse(data['conversationId']?.toString() ?? '0') ?? 0;
    if (convId <= 0) return;

    final rawMsg = data['message'];
    if (rawMsg is Map) {
      final msg = ChatMessageModel.fromJson(Map<String, dynamic>.from(rawMsg));
      final list = _messagesByConv.putIfAbsent(convId, () => []);
      if (!list.any((m) => m.maTinNhan == msg.maTinNhan)) {
        list.add(msg);
      }
    }

    _applyConversationSnapshot(data, convId);

    // If user is currently viewing this conversation and message is from opposite side, mark read
    if (_activeConversationId == convId && rawMsg is Map) {
      final senderRole = rawMsg['vaiTroGui']?.toString().toUpperCase() ?? '';
      final isFromOther = _isRestaurantRole
          ? senderRole == 'CUSTOMER'
          : senderRole == 'RESTAURANT';
      if (isFromOther) {
        markAsRead(convId);
      }
    }

    notifyListeners();
  }

  void _onConversationUpdated(dynamic data) {
    if (data is! Map) return;
    final convId = int.tryParse(data['conversationId']?.toString() ?? '0') ?? 0;
    if (convId <= 0) return;
    _applyConversationSnapshot(data, convId);
    notifyListeners();
  }

  void _applyConversationSnapshot(Map data, int convId) {
    final idx = _conversations.indexWhere((c) => c.maCuocTroChuyen == convId);
    if (idx == -1) {
      loadConversations(silent: true);
      return;
    }

    final existing = _conversations[idx];
    final unreadKhach = int.tryParse(
          data['soTinChuaDocKhach']?.toString() ?? '',
        ) ??
        existing.soTinChuaDocKhach;
    final unreadQuan = int.tryParse(
          data['soTinChuaDocQuan']?.toString() ?? '',
        ) ??
        existing.soTinChuaDocQuan;
    final unreadForMe = _activeConversationId == convId
        ? 0
        : (_isRestaurantRole ? unreadQuan : unreadKhach);

    final updated = existing.copyWith(
      tinNhanCuoi: data['tinNhanCuoi']?.toString() ?? existing.tinNhanCuoi,
      thoiGianTinCuoi: data['thoiGianTinCuoi'] != null
          ? DateTime.tryParse(data['thoiGianTinCuoi'].toString())
          : existing.thoiGianTinCuoi,
      soTinChuaDoc: unreadForMe,
      soTinChuaDocKhach: unreadKhach,
      soTinChuaDocQuan: unreadQuan,
      ngayCapNhat: DateTime.now(),
    );

    _conversations.removeAt(idx);
    _conversations.insert(0, updated);
    _recomputeTotalUnread();
  }

  void _onChatRead(dynamic data) {
    if (data is! Map) return;
    final convId = int.tryParse(data['conversationId']?.toString() ?? '0') ?? 0;
    final readerRole = data['readerRole']?.toString().toUpperCase() ?? '';
    if (convId <= 0) return;

    final list = _messagesByConv[convId];
    if (list != null) {
      final readAt = data['readAt'] != null
          ? DateTime.tryParse(data['readAt'].toString())
          : DateTime.now();
      for (var i = 0; i < list.length; i++) {
        final msg = list[i];
        // If restaurant read, customer's messages become read; if customer read, restaurant's messages become read
        final shouldMark = (readerRole == 'RESTAURANT' && msg.vaiTroGui == 'CUSTOMER') ||
            (readerRole == 'CUSTOMER' && msg.vaiTroGui == 'RESTAURANT');
        if (shouldMark && !msg.daXem) {
          list[i] = msg.copyWith(daXem: true, thoiGianXem: readAt);
        }
      }
      notifyListeners();
    }
  }

  void _recomputeTotalUnread() {
    _totalUnread = _conversations.fold(0, (sum, c) => sum + c.soTinChuaDoc);
  }

  Future<void> loadConversations({bool silent = false}) async {
    if (!silent) {
      _isLoadingConversations = true;
      _error = null;
      notifyListeners();
    }
    try {
      final list = await ChatService.getConversations();
      _conversations
        ..clear()
        ..addAll(list);
      _recomputeTotalUnread();
      _error = null;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingConversations = false;
      notifyListeners();
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      _totalUnread = await ChatService.getUnreadCount();
      notifyListeners();
    } catch (_) {}
  }

  Future<ConversationModel?> openConversation(int maQuan) async {
    _error = null;
    try {
      final conv = await ChatService.openConversation(maQuan);
      if (conv != null) {
        final idx = _conversations.indexWhere(
          (c) => c.maCuocTroChuyen == conv.maCuocTroChuyen,
        );
        if (idx == -1) {
          _conversations.insert(0, conv);
        } else {
          _conversations[idx] = conv;
        }
        _recomputeTotalUnread();
        notifyListeners();
      }
      return conv;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  void enterConversation(int conversationId) {
    _activeConversationId = conversationId;
    locator<SocketService>().joinChatRoom(conversationId);
  }

  void leaveConversation(int conversationId) {
    if (_activeConversationId == conversationId) {
      _activeConversationId = null;
    }
    locator<SocketService>().leaveChatRoom(conversationId);
  }

  Future<void> loadMessages(
    int conversationId, {
    int page = 1,
    bool silent = false,
  }) async {
    if (!silent) {
      _isLoadingMessages = true;
      _error = null;
      notifyListeners();
    }
    try {
      final res = await ChatService.getMessages(conversationId, page: page);
      final conv = res['conversation'] as ConversationModel?;
      final msgs = res['messages'] as List<ChatMessageModel>;
      final hasMore = res['hasMore'] == true;

      if (conv != null) {
        final idx = _conversations.indexWhere(
          (c) => c.maCuocTroChuyen == conv.maCuocTroChuyen,
        );
        if (idx == -1) {
          _conversations.insert(0, conv);
        } else {
          _conversations[idx] = conv;
        }
      }

      if (page == 1) {
        _messagesByConv[conversationId] = msgs;
      } else {
        final existing = _messagesByConv.putIfAbsent(conversationId, () => []);
        final existingIds = existing.map((m) => m.maTinNhan).toSet();
        final older = msgs.where((m) => !existingIds.contains(m.maTinNhan)).toList();
        _messagesByConv[conversationId] = [...older, ...existing];
      }
      _hasMoreByConv[conversationId] = hasMore;
      _error = null;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(
    int conversationId, {
    String? noiDung,
    List<String>? danhSachAnh,
    int? maDonHang,
    int? maDatBan,
  }) async {
    _isSending = true;
    _error = null;
    notifyListeners();
    try {
      final msg = await ChatService.sendMessage(
        conversationId,
        noiDung: noiDung,
        danhSachAnh: danhSachAnh,
        maDonHang: maDonHang,
        maDatBan: maDatBan,
      );
      final list = _messagesByConv.putIfAbsent(conversationId, () => []);
      if (!list.any((m) => m.maTinNhan == msg.maTinNhan)) {
        list.add(msg);
      }

      final preview = (noiDung != null && noiDung.trim().isNotEmpty)
          ? noiDung.trim()
          : '[Hình ảnh]';
      final idx = _conversations.indexWhere((c) => c.maCuocTroChuyen == conversationId);
      if (idx != -1) {
        final updated = _conversations[idx].copyWith(
          tinNhanCuoi: preview,
          thoiGianTinCuoi: msg.ngayTao,
          ngayCapNhat: msg.ngayTao,
        );
        _conversations.removeAt(idx);
        _conversations.insert(0, updated);
      }

      _error = null;
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int conversationId) async {
    final idx = _conversations.indexWhere((c) => c.maCuocTroChuyen == conversationId);
    if (idx != -1 && _conversations[idx].soTinChuaDoc > 0) {
      _conversations[idx] = _conversations[idx].copyWith(soTinChuaDoc: 0);
      _recomputeTotalUnread();
      notifyListeners();
    }
    await ChatService.markAsRead(conversationId);
  }

  void clear() {
    if (_activeConversationId != null) {
      locator<SocketService>().leaveChatRoom(_activeConversationId!);
      _activeConversationId = null;
    }
    _conversations.clear();
    _messagesByConv.clear();
    _hasMoreByConv.clear();
    _totalUnread = 0;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      final socketService = locator<SocketService>();
      socketService.unsubscribe('chat:message_new', _onChatMessageNew);
      socketService.unsubscribe('chat:read', _onChatRead);
      socketService.unsubscribe('chat:conversation_updated', _onConversationUpdated);
      socketService.offReconnect(_onSocketReconnect);
      if (_activeConversationId != null) {
        socketService.leaveChatRoom(_activeConversationId!);
      }
    } catch (_) {}
    super.dispose();
  }
}

