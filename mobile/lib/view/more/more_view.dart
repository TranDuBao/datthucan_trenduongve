import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/color_extension.dart';
import '../../common/format_utils.dart';
import '../../common/service_call.dart';
import '../../common_widget/custom_selection_sheet.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/cart_provider.dart';
import '../../common/user_role_helper.dart';
import '../../services/order_service.dart';
import '../restaurant_owner/restaurant_owner_main_view.dart';
import 'about_us_view.dart';
import 'inbox_view.dart';
import 'my_order_view.dart';
import 'order_history_view.dart';
import 'notification_view.dart';
import 'payment_details_view.dart';
import '../reservation/reservation_list_view.dart';

import '../../common/locator.dart';
import '../../services/socket_service.dart';
import '../../services/store_registration_service.dart';
import '../../services/system_info_service.dart';
import 'store_registration_view.dart';
import 'support/support_center_view.dart';
import 'widgets/store_approval_celebration_dialog.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/guest_login_dialog.dart';
import '../login/login_view.dart';
import '../../providers/notification_provider.dart';
import '../../providers/support_provider.dart';
import '../../providers/chat_provider.dart';
import '../chat/conversation_list_view.dart';

class MoreView extends StatefulWidget {
  const MoreView({super.key});

  @override
  State<MoreView> createState() => _MoreViewState();
}

class _MoreViewState extends State<MoreView> {
  int _activeOrdersCount = 0;
  String? _aboutUsSubtitle;

  @override
  void dispose() {
    locator<SocketService>().unsubscribe('store_registration_approved', _onStoreApprovedRealtime);
    locator<SocketService>().unsubscribe('store_registration_rejected', _onStoreRejectedRealtime);
    locator<SocketService>().unsubscribe('about_us:updated', _onAboutUsUpdatedRealtime);
    super.dispose();
  }

  void _onAboutUsUpdatedRealtime(dynamic _) {
    _fetchAboutUsVersion();
  }

  Future<void> _fetchAboutUsVersion() async {
    final info = await SystemInfoService.fetchAboutUs();
    if (mounted && info != null) {
      final pb = info['phienban']?.toString().trim();
      if (pb != null && pb.isNotEmpty) {
        final termsText = context.read<LanguageProvider>().languageCode == 'vi' ? 'Điều khoản' : 'Terms';
        setState(() {
          if (pb.toLowerCase().contains('điều khoản') || pb.toLowerCase().contains('terms')) {
            _aboutUsSubtitle = pb;
          } else {
            _aboutUsSubtitle = "$pb • $termsText";
          }
        });
      }
    }
  }

  void _onStoreApprovedRealtime(dynamic data) async {
    await StoreRegistrationService.refreshUserProfile();
    if (mounted) {
      setState(() {});
      StoreApprovalCelebrationDialog.show(context, onOpenStoreView: () {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const RestaurantOwnerMainView()),
          (route) => false,
        );
      });
    }
  }

  void _onStoreRejectedRealtime(dynamic data) {
    if (mounted) {
      final reason = (data is Map && data['reason'] != null) ? data['reason'].toString() : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reason.isNotEmpty
              ? context.l10n.storeRejectedReason(reason)
              : context.l10n.storeRejectedDefault),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleBecomeStore() {
    if (UserRoleHelper.isMerchant) {
      StoreApprovalCelebrationDialog.show(context, onOpenStoreView: () {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const RestaurantOwnerMainView()),
          (route) => false,
        );
      });
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (ctx) => const StoreRegistrationView()),
    );
  }


  @override
  void initState() {
    super.initState();
    if (!UserRoleHelper.isGuest) {
      locator<SocketService>().subscribe('store_registration_approved', _onStoreApprovedRealtime);
      locator<SocketService>().subscribe('store_registration_rejected', _onStoreRejectedRealtime);
      _fetchActiveOrdersCount();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<NotificationProvider>().refreshAll();
        }
      });
    }
    locator<SocketService>().subscribe('about_us:updated', _onAboutUsUpdatedRealtime);
    _fetchAboutUsVersion();
  }

  Future<void> _fetchActiveOrdersCount() async {
    if (UserRoleHelper.isGuest) return;
    final list = await OrderService.fetchMyOrders();
    if (mounted) {
      setState(() {
        // Only count orders that are still active (not completed or cancelled)
        _activeOrdersCount = list.where((o) {
          final s = o.status.toUpperCase();
          return s != 'HOAN_TAT' && s != 'DA_HUY' && s != 'COMPLETED' && s != 'CANCELLED';
        }).length;
      });
    }
  }
  void _showLanguageBottomSheet(BuildContext context) {
    final langProvider = context.read<LanguageProvider>();

    CustomSelectionSheet.show<String>(
      context: context,
      title: context.l10n.settingsSelectLanguage,
      subtitle: context.l10n.moreSelectLanguageSubtitle,
      confirmText: context.l10n.commonConfirm,
      initialValue: langProvider.languageCode,
      onConfirm: (val) {
        langProvider.setLanguage(val);
      },
      options: [
        SelectionOptionItem<String>(
          value: 'vi',
          title: context.l10n.settingsVietnamese,
          subtitle: context.l10n.moreLangViSubtitle,
          iconWidget: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFDA251D),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.star_rounded, color: Color(0xFFFFCD00), size: 22),
          ),
        ),
        SelectionOptionItem<String>(
          value: 'en',
          title: context.l10n.settingsEnglish,
          subtitle: context.l10n.moreLangEnSubtitle,
          iconWidget: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF1B365D),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              "EN",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  void _showThemeBottomSheet(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();

    CustomSelectionSheet.show<ThemeMode>(
      context: context,
      title: context.l10n.settingsSelectTheme,
      subtitle: context.l10n.moreSelectThemeSubtitle,
      confirmText: context.l10n.commonConfirm,
      initialValue: themeProvider.themeMode,
      onConfirm: (val) {
        themeProvider.setThemeMode(val);
      },
      options: [
        SelectionOptionItem<ThemeMode>(
          value: ThemeMode.light,
          title: context.l10n.settingsLightMode,
          subtitle: context.l10n.moreThemeLightSubtitle,
          iconWidget: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFFFB300),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 20),
          ),
        ),
        SelectionOptionItem<ThemeMode>(
          value: ThemeMode.dark,
          title: context.l10n.settingsDarkMode,
          subtitle: context.l10n.moreThemeDarkSubtitle,
          iconWidget: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF3F51B5),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.nightlight_round, color: Colors.white, size: 20),
          ),
        ),
        SelectionOptionItem<ThemeMode>(
          value: ThemeMode.system,
          title: context.l10n.settingsSystemMode,
          subtitle: context.l10n.moreThemeSystemSubtitle,
          iconWidget: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF607D8B),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.settings_suggest_rounded, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final theme = context.watch<ThemeProvider>();
    final notifCount = context.watch<NotificationProvider>().unreadCount;
    final unreadSupportCount = context.watch<SupportProvider>().unreadTicketsCount;
    final unreadChatCount = context.watch<ChatProvider>().totalUnread;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    String currentThemeLabel = l10n.settingsSystemMode;
    if (theme.themeMode == ThemeMode.light) currentThemeLabel = l10n.settingsLightMode;
    if (theme.themeMode == ThemeMode.dark) currentThemeLabel = "${l10n.settingsDarkMode} •";

    List moreArr = [
      {
        "index": "lang",
        "name": l10n.settingsLanguage,
        "subtitle": lang.languageCode == 'vi' ? l10n.settingsVietnamese : l10n.settingsEnglish,
        "icon": Icons.language_rounded,
        "iconBg": const Color(0xFF3D271D),
        "iconColor": TColor.primary,
      },
      {
        "index": "theme",
        "name": l10n.settingsThemeMode,
        "subtitle": currentThemeLabel,
        "icon": Icons.palette_outlined,
        "iconBg": const Color(0xFF3D2D1B),
        "iconColor": const Color(0xFFFFB300),
      },
      {
        "index": "store_chat",
        "name": lang.isEn ? "Store Messages" : "Tin nhắn cửa hàng",
        "subtitle": lang.isEn ? "Chat directly with restaurants" : "Trao đổi trực tiếp với quán ăn",
        "icon": Icons.chat_bubble_outline_rounded,
        "iconBg": const Color(0xFF3D271D),
        "iconColor": const Color(0xFFFC6011),
        "base": unreadChatCount,
      },
      {
        "index": "2",
        "name": l10n.moreMyOrder,
        "subtitle": l10n.moreMyOrderSubtitle,
        "icon": Icons.local_mall_outlined,
        "iconBg": const Color(0xFF1B332B),
        "iconColor": const Color(0xFF4CAF50),
        "base": _activeOrdersCount,
      },
      {
        "index": "reservation",
        "name": l10n.moreReservations,
        "subtitle": l10n.moreReservationsSubtitle,
        "icon": Icons.table_restaurant_rounded,
        "iconBg": const Color(0xFF1E3A2B),
        "iconColor": const Color(0xFF10B981),
      },
      {
        "index": "3",
        "name": l10n.moreNotifications,
        "subtitle": l10n.moreNotificationsSubtitle,
        "icon": Icons.notifications_none_rounded,
        "iconBg": const Color(0xFF3B1E2B),
        "iconColor": const Color(0xFFFF5252),
        "base": notifCount,
      },
      {
        "index": "4",
        "name": l10n.moreInbox,
        "subtitle": l10n.moreInboxSubtitle,
        "icon": Icons.confirmation_number_outlined,
        "iconBg": const Color(0xFF3D271D),
        "iconColor": const Color(0xFFFC6011),
      },
      {
        "index": "become_store",
        "name": l10n.moreBecomeStore,
        "subtitle": UserRoleHelper.isMerchant ? l10n.morePartnerInfoSubtitle : l10n.moreBecomeStoreSubtitle,
        "icon": Icons.storefront_outlined,
        "iconBg": const Color(0xFF3D271D),
        "iconColor": const Color(0xFFFC6011),
      },
      {
        "index": "1",
        "name": l10n.morePaymentDetails,
        "subtitle": l10n.morePaymentDetailsSubtitle,
        "icon": Icons.credit_card_rounded,
        "iconBg": const Color(0xFF1B2A3D),
        "iconColor": const Color(0xFF42A5F5),
      },
      {
        "index": "support",
        "name": l10n.moreSupportCenter,
        "subtitle": l10n.moreSupportCenterSubtitle,
        "icon": Icons.headset_mic_outlined,
        "iconBg": const Color(0xFF1E2A3A),
        "iconColor": const Color(0xFF38BDF8),
        "base": unreadSupportCount,
      },
      {
        "index": "5",
        "name": l10n.moreAboutUs,
        "subtitle": _aboutUsSubtitle ?? l10n.moreAboutUsSubtitle,
        "icon": Icons.info_outline_rounded,
        "iconBg": const Color(0xFF222638),
        "iconColor": const Color(0xFF7E57C2),
      },
      {
        "index": "6",
        "name": UserRoleHelper.isGuest
            ? (lang.isEn ? "Login" : "Đăng nhập")
            : l10n.moreLogout,
        "subtitle": UserRoleHelper.isGuest
            ? (lang.isEn ? "Log in to your account" : "Đăng nhập vào tài khoản của bạn")
            : l10n.moreLogoutSubtitle,
        "icon": UserRoleHelper.isGuest ? Icons.login_rounded : Icons.logout_rounded,
        "iconBg": UserRoleHelper.isGuest ? const Color(0xFF1B2A3D) : const Color(0xFF3D1B1B),
        "iconColor": UserRoleHelper.isGuest ? TColor.primary : const Color(0xFFFF3D00),
        "isDestructive": !UserRoleHelper.isGuest,
      },
    ];

    if (UserRoleHelper.isMerchant) {
      moreArr.insert(0, {
        "index": "store_owner",
        "name": l10n.moreRestaurantPortal,
        "subtitle": l10n.moreRestaurantPortalSubtitle,
        "icon": Icons.storefront_rounded,
        "iconBg": const Color(0xFFFC6011).withValues(alpha: 0.15),
        "iconColor": const Color(0xFFFC6011),
      });
    }

    return Scaffold(
      backgroundColor: TColor.bgOf(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 46),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.moreTitle,
                      style: TextStyle(
                        color: TColor.primaryTextOf(context),
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NotificationBell(
                          backgroundColor: TColor.cardOf(context),
                          iconColor: TColor.primaryTextOf(context),
                          border: Border.all(color: TColor.borderOf(context), width: 1),
                        ),
                        const SizedBox(width: 8),
                        Stack(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: TColor.cardOf(context),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: TColor.borderOf(context), width: 1),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              if (GuestLoginDialog.checkGuestAndPrompt(
                                context,
                                featureName: lang.isEn ? "My Orders" : "Đơn hàng của tôi",
                              )) {
                                return;
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const MyOrderView()),
                              );
                            },
                            icon: Icon(
                              Icons.shopping_cart_outlined,
                              color: TColor.primaryTextOf(context),
                              size: 20,
                            ),
                          ),
                        ),
                        Builder(
                          builder: (context) {
                            final cartCount = context.watch<CartProvider>().totalItemCount;
                            if (cartCount == 0) return const SizedBox.shrink();
                            return Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  color: TColor.primary,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "$cartCount",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: moreArr.length,
                itemBuilder: (context, index) {
                  var mObj = moreArr[index] as Map? ?? {};
                  var countBase = mObj["base"] as int? ?? 0;
                  bool isDestructive = mObj["isDestructive"] == true;

                  return GestureDetector(
                    onTap: () async {
                      switch (mObj["index"].toString()) {
                        case "store_owner":
                          Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (context) => const RestaurantOwnerMainView()),
                            (route) => false,
                          );
                          break;
                        case "lang":
                          _showLanguageBottomSheet(context);
                          break;
                        case "theme":
                          _showThemeBottomSheet(context);
                          break;
                        case "1":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Payment Details" : "Thông tin thanh toán",
                          )) {
                            break;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const PaymentDetailsView()),
                          );
                          break;
                        case "2":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "My Orders" : "Đơn hàng của tôi",
                          )) {
                            break;
                          }
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const OrderHistoryView()),
                          );
                          _fetchActiveOrdersCount();
                          break;
                        case "reservation":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Reservations" : "Đặt bàn",
                          )) {
                            break;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ReservationListView()),
                          );
                          break;
                        case "3":
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const NotificationsView()),
                          );
                          if (!context.mounted) return;
                          context.read<NotificationProvider>().refreshAll();
                          break;
                        case "4":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Vouchers & Offers" : "Voucher khuyến mãi",
                          )) {
                            break;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const InboxView()),
                          );
                          break;
                        case "become_store":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Become a Partner Store" : "Đăng ký mở quán",
                          )) {
                            break;
                          }
                          _handleBecomeStore();
                          break;
                        case "store_chat":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Store Messages" : "Tin nhắn cửa hàng",
                          )) {
                            break;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ConversationListView()),
                          );
                          break;
                        case "support":
                          if (GuestLoginDialog.checkGuestAndPrompt(
                            context,
                            featureName: lang.isEn ? "Support Center" : "Trung tâm hỗ trợ",
                          )) {
                            break;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SupportCenterView()),
                          );
                          break;
                        case "5":
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const AboutUsView()),
                          );
                          break;
                        case "6":
                          if (UserRoleHelper.isGuest) {
                            Navigator.of(context, rootNavigator: true).push(
                              MaterialPageRoute(builder: (context) => const LoginView()),
                            );
                          } else {
                            ServiceCall.showLogoutDialog(context);
                          }
                          break;
                        default:
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        color: TColor.cardOf(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDestructive
                              ? const Color(0xFF421E1E)
                              : TColor.borderOf(context),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: isDark ? (mObj["iconBg"] as Color? ?? const Color(0xFF232733)) : const Color(0xFFF5F5F7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              mObj["icon"] as IconData,
                              color: mObj["iconColor"] as Color? ?? TColor.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mObj["name"].toString(),
                                  style: TextStyle(
                                    color: isDestructive
                                        ? const Color(0xFFFF5252)
                                        : TColor.primaryTextOf(context),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (mObj["subtitle"] != null) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    mObj["subtitle"].toString(),
                                    style: TextStyle(
                                      color: (mObj["index"] == "lang" || mObj["index"] == "theme")
                                          ? TColor.primary
                                          : TColor.secondaryTextOf(context),
                                      fontSize: 12,
                                      fontWeight: (mObj["index"] == "lang" || mObj["index"] == "theme")
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (countBase > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF3B30),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                countBase.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: isDark ? const Color(0xFF525866) : const Color(0xFFCCCCCC),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
