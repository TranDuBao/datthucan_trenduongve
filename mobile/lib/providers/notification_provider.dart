import 'package:flutter/material.dart';
import '../common/locator.dart';
import '../common/user_role_helper.dart';
import '../services/fcm_push_service.dart';
import '../services/notification_service.dart';
import '../services/socket_service.dart';

class NotificationProvider extends ChangeNotifier {
  final SocketService _socketService = locator<SocketService>();

  int _unreadCount = 0;
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  NotificationModel? _latestBannerNotification;

  int get unreadCount => _unreadCount;
  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  NotificationModel? get latestBannerNotification => _latestBannerNotification;

  bool _isInitialized = false;
  final Map<String, DateTime> _recentEventKeys = {};

  bool _shouldShowRealtimeAlert(String key) {
    final now = DateTime.now();
    _recentEventKeys.removeWhere((_, ts) => now.difference(ts).inSeconds > 15);
    if (_recentEventKeys.containsKey(key)) return false;
    _recentEventKeys[key] = now;
    return true;
  }

  void initialize() {
    if (UserRoleHelper.isGuest) return;
    if (!_isInitialized) {
      _isInitialized = true;

      // Connect socket
      _socketService.connect();

      // Subscribe to notification events
      _socketService.listenToNotifications(_handleNewNotification);
      _socketService.listenToOrderUpdates(_handleOrderOrPaymentEvent);
      _socketService.listenToReservationUpdates(_handleReservationEvent);

      // Resync on reconnect
      _socketService.onReconnect(() {
        refreshAll();
      });
    }

    // Always refresh data on initialize
    refreshAll();
  }

  Future<void> refreshAll() async {
    await fetchUnreadCount();
    await fetchNotifications(refresh: true);
  }

  Future<void> fetchUnreadCount() async {
    if (UserRoleHelper.isGuest) {
      _unreadCount = 0;
      notifyListeners();
      return;
    }
    try {
      final count = await NotificationService.fetchUnreadCount();
      _unreadCount = count;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchNotifications({bool refresh = false}) async {
    if (UserRoleHelper.isGuest) {
      _notifications = [];
      _unreadCount = 0;
      notifyListeners();
      return;
    }
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await NotificationService.fetchNotificationsFromDB(page: 1, limit: 30);
      _notifications = items;
      _unreadCount = items.where((n) => n.isUnread).length;
    } catch (e) {
      _errorMessage = 'Không thể tải danh sách thông báo';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _handleNewNotification(dynamic data) {
    if (UserRoleHelper.isGuest) return;
    if (data is Map<String, dynamic>) {
      final newNotif = NotificationModel.fromJson(data);
      final dedupKey = newNotif.id > 0
          ? 'notif:${newNotif.id}'
          : 'notif:${newNotif.type}:${newNotif.title}:${newNotif.body}';
      if (!_shouldShowRealtimeAlert(dedupKey)) return;

      _unreadCount += 1;
      _notifications.insert(0, newNotif);
      _latestBannerNotification = newNotif;
      notifyListeners();

      // Hiển thị ngay lên thanh thông báo hệ thống (channel tự phát âm thanh 1 lần)
      FcmPushService.instance.showLocalNotification(
        id: newNotif.id,
        title: newNotif.title,
        body: newNotif.body,
        type: newNotif.type,
        data: newNotif.rawData ?? {
          'id': newNotif.id.toString(),
          'type': newNotif.type,
        },
      );
    } else {
      fetchUnreadCount();
    }
  }

  void _handleOrderOrPaymentEvent(dynamic data) {
    if (UserRoleHelper.isGuest) return;
    fetchUnreadCount();
    fetchNotifications(refresh: true);

    if (data is Map<String, dynamic>) {
      final orderId = data['orderId'] ?? data['maDonHang'] ?? data['id'] ?? '';
      final status = data['status'] ?? data['trangThai'] ?? '';
      final dedupKey = 'order:$orderId:$status';
      if (orderId.toString().isNotEmpty && !_shouldShowRealtimeAlert(dedupKey)) return;

      final title = data['title'] ?? 'Cập nhật đơn hàng';
      final body = data['body'] ?? data['message'] ?? 'Đơn hàng của bạn vừa có cập nhật mới';
      FcmPushService.instance.showLocalNotification(
        title: title.toString(),
        body: body.toString(),
        type: 'order',
        data: data,
      );
    }
  }

  void _handleReservationEvent(dynamic data) {
    if (UserRoleHelper.isGuest) return;
    fetchUnreadCount();
    fetchNotifications(refresh: true);

    if (data is Map<String, dynamic>) {
      final resId = data['reservationId'] ?? data['maDatBan'] ?? data['id'] ?? '';
      final status = data['status'] ?? data['trangThai'] ?? '';
      final dedupKey = 'res:$resId:$status';
      if (resId.toString().isNotEmpty && !_shouldShowRealtimeAlert(dedupKey)) return;

      final title = data['title'] ?? 'Cập nhật đặt bàn';
      final body = data['body'] ?? data['message'] ?? 'Lịch đặt bàn của bạn vừa có cập nhật mới';
      FcmPushService.instance.showLocalNotification(
        title: title.toString(),
        body: body.toString(),
        type: 'system',
        data: data,
      );
    }
  }

  void clearBanner() {
    _latestBannerNotification = null;
    notifyListeners();
  }

  /// Dọn sạch toàn bộ dữ liệu thông báo trong bộ nhớ và gỡ listener socket khi người dùng đăng xuất
  void clearAllData() {
    _socketService.offNotifications(_handleNewNotification);
    _socketService.unsubscribe('order:status_changed', _handleOrderOrPaymentEvent);
    _socketService.unsubscribe('payment:confirmed', _handleOrderOrPaymentEvent);
    _socketService.unsubscribe('reservation:status_changed', _handleReservationEvent);
    _socketService.unsubscribe('reservation:created', _handleReservationEvent);
    _recentEventKeys.clear();
    _notifications = [];
    _unreadCount = 0;
    _latestBannerNotification = null;
    _isLoading = false;
    _errorMessage = null;
    _isInitialized = false;
    notifyListeners();
  }

  Future<void> markAsRead(NotificationModel item) async {
    if (item.isUnread) {
      item.isUnread = false;
      if (_unreadCount > 0) _unreadCount -= 1;
      notifyListeners();
      await NotificationService.markAsRead(item.id);
    }
  }

  Future<void> markAllAsRead() async {
    for (var n in _notifications) {
      n.isUnread = false;
    }
    _unreadCount = 0;
    notifyListeners();
    await NotificationService.markAllAsReadApi();
  }

  @override
  void dispose() {
    _socketService.offNotifications();
    _socketService.offOrderUpdates();
    _socketService.offReservationUpdates();
    super.dispose();
  }
}
