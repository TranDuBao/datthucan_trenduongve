// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSuccess => 'Success';

  @override
  String get commonError => 'Error';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Continue';

  @override
  String get commonGetStarted => 'Get Started';

  @override
  String get commonSeeAll => 'See All';

  @override
  String get commonAll => 'All';

  @override
  String get commonViewDetail => 'View Details';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonShare => 'Share';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied to clipboard';

  @override
  String get commonUnderDevelopment => 'Feature under development';

  @override
  String get commonNotification => 'Notifications';

  @override
  String get commonQuantity => 'Quantity';

  @override
  String get commonNote => 'Note';

  @override
  String get navHome => 'Home';

  @override
  String get navMenu => 'Menu';

  @override
  String get navOffer => 'Stores';

  @override
  String get navProfile => 'Profile';

  @override
  String get navMore => 'More';

  @override
  String get navCart => 'Cart';

  @override
  String get navMyOrder => 'My Orders';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navInbox => 'Vouchers';

  @override
  String get orderModeQuickStop => 'Quick stop';

  @override
  String get orderModePreOrder => 'Pre-order';

  @override
  String get orderModeDineIn => 'Dine-in';

  @override
  String get orderModeReserveTable => 'Reserve a table';

  @override
  String get orderStatusUnpaid => 'Unpaid';

  @override
  String get orderStatusAwaitingConfirmation => 'Awaiting Confirmation';

  @override
  String get orderStatusConfirmed => 'Confirmed';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusReadyForPickup => 'Ready for Pickup';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get reservationStatusPending => 'Awaiting Confirmation';

  @override
  String get reservationStatusConfirmed => 'Confirmed';

  @override
  String get reservationStatusCompleted => 'Completed';

  @override
  String get reservationStatusCancelled => 'Cancelled';

  @override
  String get paymentMethodCash => 'Cash on pickup';

  @override
  String get paymentMethodVietQR => 'VietQR bank transfer';

  @override
  String get paymentMethodVNPay => 'VNPay e-wallet';

  @override
  String get paymentMethodMoMo => 'MoMo e-wallet';

  @override
  String get onboardingTitle1 => 'Eats Along Your Route';

  @override
  String get onboardingSubtitle1 =>
      'Discover top delicious food spots and order ahead,\nconveniently right along your travel route';

  @override
  String get onboardingTitle2 => 'Hot & Ready When You Arrive';

  @override
  String get onboardingSubtitle2 =>
      'Freshly prepared right as you pull up to pick up,\nmaximize your time with zero waiting';

  @override
  String get onboardingTitle3 => 'Smart Route & Pickup';

  @override
  String get onboardingSubtitle3 =>
      'Set your destination and track orders in real time,\nalways ready on every journey you make';

  @override
  String get onboardingPinStart => 'Start';

  @override
  String get onboardingPinStore => 'Food store';

  @override
  String get onboardingPinHome => 'Home';

  @override
  String get onboardingStorePickup1Min => '1 min pickup';

  @override
  String get onboardingStorePickupDone => '✔ Picked up';

  @override
  String get authWelcome => 'Welcome';

  @override
  String get authWelcomeBack => 'Welcome Back';

  @override
  String get authLogin => 'Login';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authLogout => 'Logout';

  @override
  String get authLoginTitle => 'Login';

  @override
  String get authLoginSubtitle =>
      'Sign in to explore thousands of delicious food spots';

  @override
  String get authSignUpTitle => 'Create New Account';

  @override
  String get authSignUpSubtitle =>
      'Sign up to explore thousands of delicious food spots';

  @override
  String get authFullName => 'Full Name';

  @override
  String get authYourEmail => 'Your Email';

  @override
  String get authAccountOrEmail => 'Account or Email';

  @override
  String get authPhone => 'Phone Number';

  @override
  String get authAddress => 'Address';

  @override
  String get authPassword => 'Password';

  @override
  String get authConfirmPassword => 'Confirm Password';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authForgotPasswordSubtitle =>
      'Enter your email to receive a verification code to reset your account password';

  @override
  String get authSendVerificationCode => 'Send Verification Code';

  @override
  String get authBackTo => 'Back to ';

  @override
  String get authResetCodeSentSuccess =>
      'Password reset code has been sent to your email!';

  @override
  String get authRequestFailed => 'Request failed';

  @override
  String get authOtpTitle => 'OTP Verification';

  @override
  String authOtpSubtitle(String email) {
    return 'A verification code was sent to $email.\nPlease enter the 6-digit code below:';
  }

  @override
  String get authOtpConfirm => 'Verify Code';

  @override
  String get authOtpDidNotReceive => 'Didn\'t receive the code? ';

  @override
  String get authOtpResend => 'Resend';

  @override
  String get authOtpInput6Digits => 'Please enter all 6 digits of the OTP code';

  @override
  String get authOtpResentSuccess =>
      'Verification code has been resent to your email';

  @override
  String get authNewPasswordTitle => 'New Password';

  @override
  String get authNewPasswordSubtitle =>
      'Please enter a new password for your account';

  @override
  String get authNewPasswordLabel => 'New Password';

  @override
  String get authConfirmNewPasswordLabel => 'Confirm New Password';

  @override
  String get authChangePasswordButton => 'Change Password';

  @override
  String get authNewPasswordRequired =>
      'Please enter both new password and confirm password';

  @override
  String get authChangePasswordSuccess =>
      'Password changed successfully! Please log in again.';

  @override
  String get authChangePasswordFailed => 'Failed to change password';

  @override
  String get authResetPassword => 'Reset Password';

  @override
  String get authRememberMe => 'Remember me';

  @override
  String get authSessionExpired => 'Session expired, please log in again.';

  @override
  String get authOrLoginWith => 'OR LOGIN WITH';

  @override
  String get authLoginGoogle => 'Google';

  @override
  String get authLoginApple => 'Apple';

  @override
  String get authDontHaveAccount => 'Don\'t have an Account? ';

  @override
  String get authAlreadyHaveAccount => 'Already have an Account? ';

  @override
  String get authRegisterNow => 'Sign Up Now';

  @override
  String get authLoginNow => 'Login Now';

  @override
  String get authLogoutConfirmTitle => 'Logout';

  @override
  String get authLogoutConfirmMessage => 'Are you sure you want to logout?';

  @override
  String get authEmailRequired => 'Please enter your email';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authAccountAndPasswordRequired =>
      'Please enter account and password';

  @override
  String get authPasswordMismatch => 'Passwords do not match';

  @override
  String get authAgreeTerms =>
      'I agree to the Terms of Service & Privacy Policy';

  @override
  String get authNameRequired => 'Please enter your full name';

  @override
  String get authEmailInvalid => 'Please enter a valid email address';

  @override
  String get authPhoneRequired => 'Please enter your phone number';

  @override
  String get authAddressRequired => 'Please enter your address';

  @override
  String get authPasswordMinLength => 'Password must be at least 6 characters';

  @override
  String get authAgreeTermsRequired =>
      'Please agree to the terms of service to continue';

  @override
  String get authSignUpSuccess => 'Registration successful!';

  @override
  String get authSignUpFailed => 'Registration failed. Please try again!';

  @override
  String get homeDeliverTo => 'CURRENT LOCATION';

  @override
  String get homePickupPoint => 'CURRENT LOCATION';

  @override
  String get homePickupHint => 'Enter starting location...';

  @override
  String get homeDestination => 'DESTINATION';

  @override
  String get homeDestinationHint => 'Choose destination...';

  @override
  String get homeFoodSearchHint => 'Search food, spots along route...';

  @override
  String get homeMyLocation => 'My Location';

  @override
  String get homeClearRoute => 'Clear route';

  @override
  String homeNavigatingToStore(String storeName) {
    return 'Navigating to: $storeName';
  }

  @override
  String homeNavigatingWithOrder(String storeName, String orderCode) {
    return 'Navigating to: $storeName (Order #$orderCode)';
  }

  @override
  String homePickedUpContinue(String storeName, String destName) {
    return 'Picked up at $storeName • Continue to $destName';
  }

  @override
  String get homeCategories => 'Categories';

  @override
  String get homePopularRestaurants => 'Popular Spots';

  @override
  String get homeNearbyRestaurants => 'Spots Near You';

  @override
  String get homeSuggestedStops => 'Suggested Stops Along Route';

  @override
  String get homeFoodSearchAlongRoute => 'SEARCH FOOD ALONG ROUTE';

  @override
  String homeSubtextTravel(int minutes) {
    return '$minutes mins travel';
  }

  @override
  String get homeSubtextQuickPickup => 'Quick pickup';

  @override
  String get homeSubtextPreOrderPrep => '~45 mins prep';

  @override
  String get homeSubtextDineInRelax => 'Dine comfortably';

  @override
  String get menuAddToCart => 'Add to Cart';

  @override
  String get menuItemDetails => 'Dish Details';

  @override
  String get menuRestaurantDetails => 'Store Info';

  @override
  String get menuSpecialInstructions => 'Instructions for Store';

  @override
  String get menuSpecialInstructionsHint =>
      'e.g. less sugar, no spicy, separate ice...';

  @override
  String get menuSize => 'Size / Portion';

  @override
  String get menuToppings => 'Extra Toppings';

  @override
  String get menuReviews => 'Dish Reviews';

  @override
  String get menuAddedToCart => 'Added to cart successfully';

  @override
  String get cartTitle => 'Cart & Pre-order';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptySubtitle => 'Explore menus and add your favorite dishes';

  @override
  String get cartExploreNow => 'Explore now';

  @override
  String get cartPickupTime => 'Estimated pickup time';

  @override
  String get cartPickupToday => 'Pick up today';

  @override
  String get cartPickupOtherDay => 'Pick up another day';

  @override
  String get cartSelectPickupTime => 'Select pickup time';

  @override
  String get cartVoucher => 'Discount Voucher';

  @override
  String get cartSelectVoucher => 'Select or enter voucher code';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDiscount => 'Voucher discount';

  @override
  String get cartTotal => 'Total payment';

  @override
  String get cartProceedCheckout => 'Proceed to checkout';

  @override
  String get checkoutTitle => 'Order Confirmation';

  @override
  String get checkoutPickupTime => 'Pickup time';

  @override
  String get checkoutPaymentMethod => 'Payment method';

  @override
  String get checkoutSelectedItems => 'Selected items';

  @override
  String get checkoutOrderNotes => 'Order notes';

  @override
  String get checkoutPlaceOrder => 'Place Order Now';

  @override
  String get checkoutSuccessTitle => 'Order Placed Successfully!';

  @override
  String get checkoutSuccessSubtitle =>
      'Your order has been sent to the store. It will be ready right when you arrive.';

  @override
  String get checkoutViewOrder => 'View Order';

  @override
  String get orderHistoryTitle => 'My Orders';

  @override
  String get orderHistoryTabActive => 'Active';

  @override
  String get orderHistoryTabCompleted => 'History';

  @override
  String get orderHistoryEmpty => 'No orders yet';

  @override
  String get orderDetailTitle => 'Order Details';

  @override
  String get orderCode => 'Order Code';

  @override
  String get orderPickupEstimate => 'Estimated pickup time';

  @override
  String get orderCancelReason => 'Cancellation reason:';

  @override
  String get orderReviewButton => 'Review';

  @override
  String get orderReorderButton => 'Reorder';

  @override
  String get orderCancelButton => 'Cancel order';

  @override
  String get orderStepperStep1 => 'Awaiting Confirmation';

  @override
  String get orderStepperStep2 => 'Confirmed';

  @override
  String get orderStepperStep3 => 'Preparing';

  @override
  String get orderStepperStep4 => 'Ready for Pickup';

  @override
  String get orderStepperStep5 => 'Completed';

  @override
  String get orderStepperUnpaidBanner => 'Unpaid (Awaiting VietQR payment)';

  @override
  String get orderStepperUnpaidNote =>
      'The store will start preparing once your payment is completed.';

  @override
  String get orderStepperCancelledBanner => 'Order has been cancelled';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsThemeMode => 'Theme Mode';

  @override
  String get settingsSelectLanguage => 'Select Language';

  @override
  String get settingsSelectTheme => 'Select Theme Mode';

  @override
  String get settingsVietnamese => 'Tiếng Việt';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsLightMode => 'Light Mode';

  @override
  String get settingsDarkMode => 'Dark Mode';

  @override
  String get settingsSystemMode => 'System Default';

  @override
  String get moreTitle => 'More';

  @override
  String get moreLanguageSubtitle => 'Display language';

  @override
  String get morePaymentDetails => 'Payment Details';

  @override
  String get morePaymentDetailsSubtitle => 'Cards & e-wallets';

  @override
  String get moreMyOrder => 'My Orders';

  @override
  String get moreMyOrderSubtitle => 'History & tracking';

  @override
  String get moreReservations => 'My Reservations';

  @override
  String get moreReservationsSubtitle => 'Manage table bookings & schedules';

  @override
  String get moreNotifications => 'Notifications';

  @override
  String get moreNotificationsSubtitle => 'Deals & important news';

  @override
  String get moreInbox => 'Vouchers for me';

  @override
  String get moreInboxSubtitle => 'Vouchers & promo codes';

  @override
  String get moreBecomeStore => 'Become a Store Partner';

  @override
  String get moreBecomeStoreSubtitle => 'Register to sell on Food Route';

  @override
  String get morePartnerInfoSubtitle => 'Partner management & info';

  @override
  String get moreRestaurantPortal => 'Restaurant Portal';

  @override
  String get moreRestaurantPortalSubtitle => 'Manage orders, menu & revenue';

  @override
  String get moreSupportCenter => 'Support Center';

  @override
  String get moreSupportCenterSubtitle => 'Hotline, FAQ & Feedback';

  @override
  String get moreAboutUs => 'About Us';

  @override
  String get moreAboutUsSubtitle => 'Version v1.0.0 • Terms';

  @override
  String get moreLogout => 'Logout';

  @override
  String get moreLogoutSubtitle => 'Sign out current account';

  @override
  String get moreSelectLanguageSubtitle =>
      'Select your primary display language';

  @override
  String get moreSelectThemeSubtitle => 'Choose app appearance theme mode';

  @override
  String get moreLangViSubtitle => 'System default';

  @override
  String get moreLangEnSubtitle => 'Global language';

  @override
  String get moreThemeLightSubtitle => 'Bright & vibrant interface';

  @override
  String get moreThemeDarkSubtitle => 'Easy on eyes, saves battery';

  @override
  String get moreThemeSystemSubtitle => 'Sync with OS system settings';

  @override
  String storeRejectedReason(String reason) {
    return 'Store registration rejected: $reason';
  }

  @override
  String get storeRejectedDefault =>
      'Your store registration has not been approved.';

  @override
  String get menuConvenientPickup => 'CONVENIENT PICKUP';

  @override
  String get menuLocating => 'Locating...';

  @override
  String get menuSearchFoodHint => 'Search beef pho, broken rice, milk tea...';

  @override
  String get menuFeaturedTitle => 'Featured Restaurant Menu';

  @override
  String menuGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Categories',
      one: '1 Category',
    );
    return '$_temp0';
  }

  @override
  String get menuReadyPickupSubtitle => 'Ready packed, 1-minute quick pickup';

  @override
  String get menuFreshCookedSubtitle =>
      'Freshly cooked • 24h traditional spices';

  @override
  String menuServingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items available',
      one: '1 item available',
    );
    return '$_temp0';
  }

  @override
  String get menuNoCategories => 'No categories found in database';

  @override
  String get menuReloadButton => 'Reload Menu';

  @override
  String get menuRoutePickupTitle => 'Convenient Route Pickup';

  @override
  String get menuViewMap => 'Map';

  @override
  String menuDistanceForm(String dist, int min) {
    return 'From $dist away • Quick prep from ${min}m';
  }

  @override
  String get storeRouteHeader => 'ROUTE STORES';

  @override
  String get storeNearbyTitle => 'Stores Near You';

  @override
  String get storeNoFound => 'No stores found in this category';

  @override
  String get storeReloadButton => 'Reload Store List';

  @override
  String get storeFilterAll => 'All';

  @override
  String get cartPickupNote =>
      'Food will be prepared and ready by the store at the selected time.';

  @override
  String get cartShippingFee => 'Delivery Fee';

  @override
  String get cartShippingFree => '0đ (Self pickup)';

  @override
  String get cartPickupTimeInvalid =>
      'Pickup time must be at least 5 minutes from now!';

  @override
  String get cartProceedConfirm => 'Confirm Order & Pay';

  @override
  String get voucherTabAll => 'All';

  @override
  String get voucherTabDiscount => 'Discount Codes';

  @override
  String get voucherTabSaved => 'Saved Vouchers';

  @override
  String get voucherEmptyWallet => 'No vouchers in your wallet yet';

  @override
  String get voucherEmptyWalletSubtitle =>
      'Tap \'Collect\' to save discount codes to wallet';

  @override
  String get voucherEmptyAvailable => 'No available vouchers right now';

  @override
  String get voucherEmptyAvailableSubtitle =>
      'All vouchers may have been collected or expired';

  @override
  String get voucherCodeLabel => 'Code';

  @override
  String get voucherExpiryLabel => 'Expires';

  @override
  String get voucherStatusSaved => 'Saved';

  @override
  String get voucherActionCollect => 'Collect';

  @override
  String voucherCollectedSuccess(String code) {
    return 'Code $code saved to your wallet!';
  }

  @override
  String get voucherCollectFailed => 'Failed to save voucher';

  @override
  String get voucherSelectTitle => 'Select Promotion & Voucher';

  @override
  String get voucherInputHint => 'Enter promo code...';

  @override
  String get voucherInputRequired => 'Please enter a voucher code';

  @override
  String get voucherInvalid => 'Invalid voucher code';

  @override
  String get singleStoreWarningTitle => 'Only 1 store per order';

  @override
  String get singleStoreWarningPart1 => 'You have items from ';

  @override
  String get singleStoreWarningPart2 =>
      ' in your cart.\n\nPlease complete checkout before ordering from ';

  @override
  String singleStoreWarningCartBadge(int count, String price) {
    return 'Cart has $count items ($price)';
  }

  @override
  String get singleStoreWarningPayExisting => 'Checkout current cart first';

  @override
  String get singleStoreWarningClearAndOrder =>
      'Clear cart & order from new store';

  @override
  String get orderCancelledTitle => 'Order has been cancelled';

  @override
  String get orderCancelledDefaultMsg =>
      'Unpaid order has been successfully cancelled.\nNo refund transaction incurred.';

  @override
  String get orderCancelledBackHome => 'Back to Home';

  @override
  String get orderCancelledViewOrder => 'View Orders';

  @override
  String get orderEnjoyMealTitle => 'Enjoy Your Meal!';

  @override
  String get orderEnjoyMealSubtitle =>
      'Picked up successfully. Have a safe and pleasant journey!';

  @override
  String get orderEnjoyMealContinue => 'Complete & Continue Journey';

  @override
  String get orderEnjoyMealReviewMap => 'Review map (if tapped by mistake)';

  @override
  String get modalFeedbackThanksTitle => 'Thank you!';

  @override
  String get modalFeedbackThanksMessage =>
      'Your feedback has been recorded. Food Route team will always strive to improve and provide the best service!';

  @override
  String get modalFeedbackBadge => 'FEEDBACK RECORDED';

  @override
  String get profilePaymentDetails => 'Payment Details';

  @override
  String get profileAboutUs => 'About Us';

  @override
  String get profileChangeAddress => 'Change Address';

  @override
  String formatItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String formatMinuteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mins',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String formatTableCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tables',
      one: '1 table',
    );
    return '$_temp0';
  }

  @override
  String get formatJustNow => 'Just now';

  @override
  String formatMinutesAgo(int count) {
    return '$count mins ago';
  }

  @override
  String formatHoursAgo(int count) {
    return '$count hours ago';
  }

  @override
  String formatDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get cartSelectOrInputVoucher => 'Select or enter Voucher code';

  @override
  String get cartVoucherDirectDiscount => 'Direct discount for pre-order';

  @override
  String cartVoucherAppliedDiscount(String amount) {
    return 'Discounted -$amount';
  }

  @override
  String get storeStatusOpen => 'Open';

  @override
  String get storeStatusClosed => 'Closed';

  @override
  String get storeDineInReservation => 'Reserve a table (Dine-in)';

  @override
  String get storeTabAll => 'All';

  @override
  String get storeTabMenu => 'Menu';

  @override
  String get storeEmptyItems => 'No food items in this restaurant yet';

  @override
  String storeFloatingCartTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Total payment ($_temp0)';
  }

  @override
  String get storeFloatingOrderNow => 'Order Now';

  @override
  String get quickCatDiscount50 => '50% Off Dishes';

  @override
  String get quickCatBobaCoffee => 'Milk Tea / Coffee';

  @override
  String get quickCatHotNoodles => 'Hot Pho & Noodles';

  @override
  String get quickCatHotLunch => 'Hot Lunch Rice';

  @override
  String get quickCatBanhMiFast => 'Banh Mi & Fast Food';

  @override
  String get quickCatSnacks => 'Snacks & Sides';

  @override
  String get quickCatEatClean => 'Eat Clean Healthy';

  @override
  String get quickCatPickup0d => '0Đ Route Pickup';

  @override
  String menuFilteringBy(String category, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Filtering by: $category ($_temp0)';
  }

  @override
  String menuSearchResultsCount(String query, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Results for \'$query\' ($_temp0)';
  }

  @override
  String get menuClearFilter => 'Clear filter';

  @override
  String get storeFilterPho => 'Pho';

  @override
  String get storeFilterNoodles => 'Noodles';

  @override
  String get storeFilterRice => 'Rice';

  @override
  String get storeFilterCoffee => 'Coffee';

  @override
  String get storeFilterMilkTea => 'Milk Tea';

  @override
  String get storeFilterPastry => 'Pastry';

  @override
  String get storeFilterBanhMi => 'Banh Mi';

  @override
  String get storeFilterBirthdayCake => 'Birthday Cake';

  @override
  String get storeFilterIceCream => 'Ice Cream';

  @override
  String get storeBadgeRouteDiscount10k => '10K ROUTE OFFER';

  @override
  String get storePrepTime15to20 => '15-20 mins';

  @override
  String get storeFeaturedDishes => 'Featured dishes:';

  @override
  String get storeGiftRoutePickup => 'Pre-order for route pickup';

  @override
  String get storeViewMenu => 'View menu';

  @override
  String get storeCuisineVietnamese => 'Vietnamese food';

  @override
  String get storeRouteSpecialty => 'Route specialty';

  @override
  String storeRatingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count Ratings)',
      one: '(1 Rating)',
    );
    return '$_temp0';
  }

  @override
  String get paymentOptionsTitle => 'Payment Options';

  @override
  String get paymentOptionsSubtitle =>
      'Choose your default e-wallet or online payment gateway when placing pre-orders.';

  @override
  String get paymentCashlessBannerTitle => 'Online Payment (Cashless)';

  @override
  String get paymentCashlessBannerSubtitle =>
      'All Pre-Order meals are automatically processed and verified via e-wallet.';

  @override
  String get paymentGatewaysSectionTitle => 'E-WALLETS & PAYMENT GATEWAYS';

  @override
  String paymentGatewaysAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count GATEWAYS AVAILABLE',
      one: '1 GATEWAY AVAILABLE',
    );
    return '$_temp0';
  }

  @override
  String get paymentPciSecurityFootnote =>
      'PCI-DSS Level 1 Security & 256-bit SSL Encryption';

  @override
  String get paymentReconciliationFootnote =>
      'Transactions are automatically verified directly through payment gateways';

  @override
  String get paymentHeaderSslSub => 'Secured with 256-bit SSL encryption';

  @override
  String paymentDefaultToast(String name) {
    return 'Selected $name as your default payment wallet';
  }

  @override
  String get paymentTagRecommended => 'RECOMMENDED';

  @override
  String get paymentTagPopular => 'POPULAR';

  @override
  String get paymentTagConvenient => 'CONVENIENT';

  @override
  String get paymentTagNationwide => 'NATIONWIDE';

  @override
  String get paymentVietqrSub =>
      'Scan 24/7 bank QR code with automated 3-second instant confirmation.';

  @override
  String get paymentMomoSub =>
      'One-touch payment via MoMo e-wallet or linked MoMo QR code.';

  @override
  String get paymentZaloPaySub =>
      'Fast and secure checkout via ZaloPay & Zalo e-wallet app.';

  @override
  String get paymentVnpaySub =>
      'National payment gateway, scan directly from all banking applications.';

  @override
  String get addCardTitle => 'Add Credit/Debit Card';

  @override
  String get addCardNumberHint => 'Card Number';

  @override
  String get addCardExpiryLabel => 'Expiry';

  @override
  String get addCardMonthHint => 'MM';

  @override
  String get addCardYearHint => 'YYYY';

  @override
  String get addCardSecurityCodeHint => 'Card Security Code (CVV/CVC)';

  @override
  String get addCardFirstNameHint => 'First Name';

  @override
  String get addCardLastNameHint => 'Last Name';

  @override
  String get addCardRemoveAnytime => 'You can remove this card at anytime';

  @override
  String get addCardButton => 'Add Card';

  @override
  String get orderConfirmCancelTitle => 'Confirm Order Cancellation';

  @override
  String orderConfirmCancelContent(String id) {
    return 'Are you sure you want to cancel order #$id? This action cannot be undone.';
  }

  @override
  String orderConfirmCancelPrompt(String id, String restaurant) {
    return 'Are you sure you want to cancel order #$id at $restaurant?';
  }

  @override
  String get orderConfirmCancelWarning =>
      'This cancellation cannot be undone once confirmed.';

  @override
  String get orderKeepOrderBtn => 'Keep Order';

  @override
  String get orderConfirmCancelAction => 'Cancel Order';

  @override
  String orderCancelSuccessMsg(String id) {
    return 'Order #$id has been cancelled successfully.';
  }

  @override
  String orderCancelFailedMsg(String id) {
    return 'Failed to cancel order #$id. Please try again.';
  }

  @override
  String orderCancelNotAllowed(int stepNum) {
    return 'Order is at Step $stepNum (Kitchen preparing). Cannot cancel at this stage!';
  }

  @override
  String get orderCancellingProgress => 'Cancelling order...';

  @override
  String orderUnpaidSectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ORDERS',
      one: '1 ORDER',
    );
    return 'AWAITING PAYMENT ($_temp0)';
  }

  @override
  String get orderUnpaidSectionSub => 'Store has not accepted order';

  @override
  String orderPreparingSectionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ORDERS',
      one: '1 ORDER',
    );
    return 'PREPARING & PICKUP ($_temp0)';
  }

  @override
  String get orderPreparingSectionSub => 'Live updates';

  @override
  String get orderCompletedSectionTitle => 'Picked up order history';

  @override
  String get orderCancelledSectionTitle => 'Cancelled orders';

  @override
  String get orderContactRestaurant => 'Contact restaurant';

  @override
  String get orderCallNow => 'Call now';

  @override
  String get orderCallClose => 'Close';

  @override
  String get notifCravingSomething => 'Craving something?';

  @override
  String get notifDiscoverFoodNearYou => 'Discover delicious meals near you';

  @override
  String get notifOrderNow => 'Order now';

  @override
  String get notifAllRead => 'All caught up';

  @override
  String notifNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new notifications',
      one: '1 new notification',
    );
    return '$_temp0';
  }

  @override
  String get notifPeriodToday => 'TODAY';

  @override
  String get notifPeriodEarlier => 'EARLIER';

  @override
  String get notifMarkAllRead => 'Mark all as read';

  @override
  String get notifTabAll => 'All';

  @override
  String get notifTabOrders => 'Orders';

  @override
  String get notifTabPromos => 'Deals';

  @override
  String get notifTabSystem => 'System';

  @override
  String get notifEmpty => 'You have no notifications yet';

  @override
  String get notifSecurityEncrypted =>
      'All notifications are securely encrypted';

  @override
  String voucherRemaining(int qty, int total) {
    return 'Remaining: $qty/$total';
  }

  @override
  String voucherRewardsSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count available',
      one: '1 available',
    );
    return 'Food Route Rewards & Deals ($_temp0)';
  }

  @override
  String get voucherUseNow => 'USE NOW';

  @override
  String get supportHeroTitle => 'Help Center';

  @override
  String get supportHeroDesc =>
      'Food Route is always ready to assist and answer any of your questions.';

  @override
  String get supportSecIncidentChat => 'Report Incident & Live Chat';

  @override
  String get supportSecIncidentChatSub =>
      'Direct conversation with Admin support team';

  @override
  String get supportSecDirectContact => 'Direct Contact';

  @override
  String get supportSecDirectContactSub =>
      'Dedicated customer care service team';

  @override
  String get supportSecFaqFeedback => 'FAQ & Quick Help';

  @override
  String get supportSecFaqFeedbackSub => 'Find answers or send feedback';

  @override
  String get supportViewTickets => 'My Support Tickets';

  @override
  String get supportCreateTicket => 'Create New Ticket';

  @override
  String get supportCustomerHotline => 'Customer Care Hotline';

  @override
  String get supportOnlineEmail => 'Online Support Email';

  @override
  String get supportFaqTitle => 'Frequently Asked Questions (FAQ)';

  @override
  String get supportFeedbackTitle => 'Send Your Feedback';

  @override
  String supportDialError(String phone) {
    return 'Unable to launch phone dialer. Copied hotline $phone to clipboard.';
  }

  @override
  String supportCopyEmailSuccess(String email) {
    return 'Copied support email ($email) to clipboard.';
  }

  @override
  String get supportFeedbackTopic => 'Feedback topic';

  @override
  String get supportFeedbackInputTitle => 'Title';

  @override
  String get supportFeedbackDetail => 'Detailed content';

  @override
  String get supportFeedbackAttachImages => 'Attach images';

  @override
  String get supportFeedbackSubmit => 'Submit feedback';

  @override
  String get supportFeedbackThanksTitle => 'Thank you!';

  @override
  String get supportFeedbackMaxImages => 'Maximum 3 images allowed.';

  @override
  String get supportFeedbackUploadFailed =>
      'Image upload failed. Please try again!';

  @override
  String get supportFeedbackFailedMsg => 'Failed to send feedback';

  @override
  String get supportFaqSearchHint => 'Search questions...';

  @override
  String get supportFaqEmpty => 'No matching questions found';

  @override
  String get aboutCoreValues => 'Core Values';

  @override
  String get aboutStandard5Star => '5-Star Standard';

  @override
  String get aboutStoreCommitment => 'Our Commitment';

  @override
  String aboutVersionPrefix(String version) {
    return 'Version $version • FoodRoute Official';
  }

  @override
  String get aboutCopyrightDefault =>
      '© 2026 FoodRoute Inc. All rights reserved.';

  @override
  String get storeStatusTitle => 'Partner Registration Status';

  @override
  String get storeStatusReviewing => 'Under Review';

  @override
  String get storeStatusApproved => 'Approved';

  @override
  String get storeStatusRejected => 'Not Approved';

  @override
  String get storeStatusActionManage => 'Enter Store Management';

  @override
  String get storeStatusActionReapply => 'Resubmit Registration';

  @override
  String get supportMyTicketsTitle => 'Your Support Tickets';

  @override
  String get supportNewReportBtn => 'New Report';

  @override
  String get supportStatusNew => 'New';

  @override
  String get supportStatusProcessing => 'Processing';

  @override
  String get supportStatusResolved => 'Resolved';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String get supportNoTicketsTitle => 'No support tickets yet';

  @override
  String get supportNoTicketsDesc =>
      'If you encounter any issues with orders or the app, tap \"New Report\" below for direct assistance.';

  @override
  String supportNewMessagesCount(int count) {
    return '$count new messages';
  }

  @override
  String get supportCreateTitle => 'Report an Issue';

  @override
  String get supportCreateIssueTypeLabel => 'Issue Category *';

  @override
  String get supportIssueOrder => 'Order';

  @override
  String get supportIssuePayment => 'Payment';

  @override
  String get supportIssueRestaurant => 'Restaurant';

  @override
  String get supportIssueAppBug => 'App Bug';

  @override
  String get supportIssueOther => 'Other';

  @override
  String get supportOrderIdRelatedLabel => 'Related Order ID (Optional)';

  @override
  String get supportOrderIdRelatedHint => 'e.g. 1234';

  @override
  String get supportIssueDescLabel => 'Detailed Description *';

  @override
  String get supportIssueDescHint =>
      'Please describe the problem clearly so our team can assist you quickly...';

  @override
  String get supportIssueDescMinLength =>
      'Please describe the issue (at least 5 characters)';

  @override
  String get supportIssuePhotosLabel => 'Illustrative Photos';

  @override
  String supportIssuePhotosCount(int count) {
    return '$count/3 photos';
  }

  @override
  String get supportAddPhoto => 'Add photo';

  @override
  String get supportCreateSubmitBtn => 'Submit Report & Start Chat';

  @override
  String supportChatHeader(int id) {
    return 'Support #$id';
  }

  @override
  String get supportChatClosedNotice => 'This support ticket is closed.';

  @override
  String get supportChatSenderYou => 'You';

  @override
  String get supportChatSenderAdmin => 'Food Route Admin';

  @override
  String get supportChatStatusSeen => 'Seen';

  @override
  String get supportChatStatusSent => 'Sent';

  @override
  String get supportChatInputHint => 'Type your message...';

  @override
  String get supportChatInputClosedHint => 'Support ticket is closed';

  @override
  String get orderTabProcessing => 'Processing';

  @override
  String get orderTabCompleted => 'Completed';

  @override
  String orderCompletedCountBadge(int count) {
    return '$count completed';
  }

  @override
  String get orderEmptyProcessing => 'No processing orders yet';

  @override
  String get orderStepPlaced => 'Placed';

  @override
  String get orderStepConfirmed => 'Confirmed';

  @override
  String get orderStepPreparing => 'Preparing';

  @override
  String get orderStepReady => 'Ready';

  @override
  String get orderStepPickedUp => 'Picked up';

  @override
  String get orderSelfPickup => 'Self pickup';

  @override
  String get orderTotalLabel => 'Total';

  @override
  String get orderCancelBtn => '✕ Cancel';

  @override
  String get orderStepTitlePlaced => 'Step 1: Order placed';

  @override
  String get orderStepSubPlaced => 'Store is receiving order';

  @override
  String get orderStepTitleConfirmed => 'Step 2: Store confirmed';

  @override
  String orderStepSubConfirmedPickup(String time) {
    return 'Est. pickup: $time';
  }

  @override
  String get orderStepSubConfirmedApproved => 'Store approved order';

  @override
  String get orderStepTitlePreparing => 'Step 3: Preparing food';

  @override
  String get orderStepSubPreparing => 'Kitchen is preparing';

  @override
  String get orderStepTitleReady => 'Step 4: Ready for pickup';

  @override
  String get orderStepSubReady => 'Ready to pick up now';

  @override
  String get orderStatusBadgePickedUp => '● Picked up';

  @override
  String get orderStatusBadgeCancelled => '● Cancelled';

  @override
  String get orderReviewBtn => 'Review';

  @override
  String get orderReviewedBtn => 'Reviewed';

  @override
  String get orderReorderBtn => 'Reorder';

  @override
  String get checkoutPreOrderTitle => 'Confirm Pre-Order';

  @override
  String get checkoutPickupTimeScheduled => 'Pickup Time';

  @override
  String get checkoutPayWithVietQR => 'Pay with VietQR / PayOS';

  @override
  String get checkoutDishSubtotal => 'Items subtotal';

  @override
  String checkoutDiscountWithCode(String code) {
    return 'Discount ($code)';
  }

  @override
  String get checkoutDeliveryFee => 'Delivery fee';

  @override
  String get checkoutFreeSelfPickup => '0đ (Self pickup)';

  @override
  String get checkoutTotalPayment => 'Total payment';

  @override
  String get checkoutCompleteOrder => 'Complete Order';

  @override
  String get vietqrPaymentTitle => 'VietQR / PayOS Payment';

  @override
  String vietqrOrderCodeAmount(String id, String amount) {
    return 'Order ID: #DH-$id • $amountđ';
  }

  @override
  String get vietqrBank => 'Bank';

  @override
  String get vietqrAccountNumber => 'Account Number';

  @override
  String get vietqrAccountName => 'Account Holder';

  @override
  String get vietqrTransferContent => 'Transfer Memo';

  @override
  String get vietqrExactMemoNotice =>
      'Please keep the exact transfer memo for the system to automatically verify your order.';

  @override
  String get vietqrAutoDetecting => 'Automatically verifying payment...';

  @override
  String get vietqrCancelOrderBtn => 'Cancel order';

  @override
  String get vietqrCancelDialogTitle => 'Cancel order?';

  @override
  String vietqrCancelDialogDesc(String id, String amount) {
    return 'Order #$id ($amountđ) will be cancelled and cannot be restored.';
  }

  @override
  String get vietqrContinuePaymentBtn => 'Continue Payment';

  @override
  String get vietqrConfirmCancelBtn => 'Confirm Cancel';

  @override
  String get vietqrCancelFailed => 'Failed to cancel order. Please try again.';

  @override
  String get notifPeriodThisWeek => 'THIS WEEK';

  @override
  String get notifTitlePaymentSuccess => 'Payment Successful';

  @override
  String get notifTitleOrderCompleted => 'Order Completed';

  @override
  String get notifTitleFoodReady => 'Food is Ready';

  @override
  String get notifTitleFoodPreparing => 'Preparing Food';

  @override
  String get notifTitleOrderConfirmed => 'Order Confirmed';

  @override
  String get notifTitleOrderCancelled => 'Order Cancelled';

  @override
  String get notifTagPaid => 'Paid';

  @override
  String get notifTagPreparing => 'Preparing';

  @override
  String get notifTagReady => 'Ready';

  @override
  String get notifTagCompleted => 'Completed';

  @override
  String get notifTagDelivering => 'Delivering';

  @override
  String get notifTagCancelled => 'Cancelled';

  @override
  String get flashSaleTitle => 'Flash Sale Deals';

  @override
  String get flashSaleEndsIn => 'ENDS IN';

  @override
  String get flashSaleBannerSubtitle =>
      '20 random items • Refreshed every 5 hours';

  @override
  String flashSalePrepTimeMin(int time) {
    return '${time}m';
  }

  @override
  String flashSaleSoldCount(int count) {
    return '$count sold';
  }

  @override
  String get flashSaleSellingFast => 'Selling fast';

  @override
  String flashSaleRemaining(int count) {
    return '$count left';
  }

  @override
  String get routeClearTraffic => 'Clear route';

  @override
  String get routeClearTrafficDetail => 'Clear route, no traffic congestion';

  @override
  String routeTrafficStatusLabel(String status) {
    return 'Traffic: $status';
  }

  @override
  String routeTrafficStatusDetail(String status) {
    return 'Traffic condition: $status';
  }

  @override
  String get trafficStatusSmooth => 'Smooth';

  @override
  String get trafficStatusSlow => 'Slow';

  @override
  String get trafficStatusModerate => 'Moderate traffic';

  @override
  String get trafficStatusHeavy => 'Heavy traffic';

  @override
  String get routeDineInHeader => 'DINE-IN';

  @override
  String get routePreOrderHeader => 'PRE-ORDER';

  @override
  String get routeQuickStopHeader => 'QUICK STOP';

  @override
  String routeMinutesApprox(int minutes) {
    return '~$minutes mins';
  }

  @override
  String get routeConvenientBadge => 'ON ROUTE';

  @override
  String get routeSearchingBadge => 'SEARCHING';

  @override
  String get routeStopoverBadge => 'STOPOVER';

  @override
  String get routeZeroStoresBadge => '0 STORES';

  @override
  String routeStopoverBanner(String storeName) {
    return 'Pickup stopover: $storeName';
  }

  @override
  String routeSearchingFoodAlong(String keyword) {
    return 'Searching: \"$keyword\" along route...';
  }

  @override
  String routeNoStoresForKeyword(String keyword) {
    return 'No restaurants found for \"$keyword\" along this route';
  }

  @override
  String routeFoundStoresForKeyword(int count, String keyword) {
    return 'Found $count restaurants with \"$keyword\" along route';
  }

  @override
  String get routeDefaultCommuteBanner =>
      'On your commute • Pre-order and pick up without waiting';

  @override
  String get routeConfirmDineIn => 'Confirm dine-in route';

  @override
  String get routeConfirmPreOrder => 'Confirm pre-order route';

  @override
  String get routeConfirmQuickStop => 'Confirm quick stop route';

  @override
  String get routeDirectionsTitle => 'Turn-by-turn directions';

  @override
  String routeStepsCount(int count) {
    return '$count steps';
  }

  @override
  String routeArriveAt(String time) {
    return 'Arrive at $time';
  }

  @override
  String get routeNoDirectionsData => 'No directions data available';

  @override
  String routeTrafficDelayed(String delay) {
    return 'Estimated delay $delay due to traffic';
  }

  @override
  String get routeGoStraight => 'Go straight';

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes mins';
  }

  @override
  String trafficDelayMinutes(int minutes) {
    return '+$minutes mins';
  }

  @override
  String trafficDelayHours(String hours) {
    return '+$hours hr';
  }

  @override
  String routeRestaurantsTitle(int count) {
    return 'Restaurants along route ($count)';
  }

  @override
  String get routeRestaurantsSubtitle => 'Convenient pickup • No detours';

  @override
  String get routeNoRestaurantsFound =>
      'Loading or no restaurants directly along this route';

  @override
  String get routeExploreFullMenu => 'Explore full menu';

  @override
  String get routeOnRoute => 'Right on route';

  @override
  String routeDetourMeters(int dist) {
    return 'Detour ${dist}m';
  }

  @override
  String routePrepTimeApprox(int time) {
    return 'Prep ~$time mins';
  }

  @override
  String get routeDistanceLabel => 'Distance: ';

  @override
  String get routeViewMenu => 'View Menu';

  @override
  String get badgeNew => 'New';

  @override
  String get restaurantDefaultName => 'Restaurant';

  @override
  String get pickupAddressDefault => 'Self-pickup address';

  @override
  String get placeTypeLocation => 'Location';

  @override
  String get placeTypeRestaurant => 'Restaurant';

  @override
  String get placeTypeHotel => 'Hotel';

  @override
  String get placeTypeHospital => 'Hospital';

  @override
  String get placeTypeSchool => 'School';

  @override
  String get placeTypeCafe => 'Café';

  @override
  String get placeTypeBank => 'Bank';

  @override
  String get placeTypePark => 'Park';

  @override
  String get placeTypeAirport => 'Airport';

  @override
  String get mapDirectionsHere => 'Directions here';

  @override
  String get mapSetAsStart => 'Set as start point';

  @override
  String mapCopiedCoordinates(String coord) {
    return 'Copied coordinates: $coord';
  }

  @override
  String voucherAppliedCode(String code) {
    return 'Applied: $code';
  }

  @override
  String voucherDiscountAmount(String amount) {
    return 'Discount: -$amount';
  }

  @override
  String get voucherRemove => 'Remove';

  @override
  String get voucherAvailableTitle => 'Available promo codes';

  @override
  String get voucherNoAvailableFromStore =>
      'No vouchers available from this restaurant';

  @override
  String voucherMinOrder(String amount) {
    return 'From $amount';
  }

  @override
  String get voucherAppliedStatus => 'Used';

  @override
  String get voucherNotEligibleStatus => 'Ineligible';

  @override
  String pickupDistanceAway(String distance) {
    return '$distance away';
  }

  @override
  String pickupInMinutes(int minutes) {
    return 'Pickup in ${minutes}m';
  }

  @override
  String get routeDetails => 'Details';

  @override
  String get routeViewSegmentDetails => 'View route segment details';

  @override
  String get menuItemSoldOut => 'Sold out';

  @override
  String cartAddedSuccess(String name) {
    return 'Added \"$name\" to cart';
  }

  @override
  String itemSoldCount(int count) {
    return '$count sold';
  }

  @override
  String get voucherRemovedSuccess => 'Voucher removed';

  @override
  String voucherAppliedSuccess(String code, String amount) {
    return 'Applied promo code $code (Save $amount)';
  }

  @override
  String get voucherNetworkError =>
      'Cannot verify voucher code. Please check your connection.';

  @override
  String voucherDiscountPercent(int percent) {
    return '$percent% off';
  }

  @override
  String voucherDiscountPercentMax(int percent, String maxAmount) {
    return '$percent% off (Up to $maxAmount)';
  }

  @override
  String voucherDiscountFixed(String amount) {
    return '$amount off';
  }

  @override
  String get paymentSuccessTitle => 'Payment Successful!';

  @override
  String get paymentSuccessSubtitle =>
      'Your transaction has been confirmed. The store will prepare your food shortly.';

  @override
  String get paymentSuccessOrderId => 'Order ID';

  @override
  String get paymentSuccessAmount => 'Amount Paid';

  @override
  String get paymentSuccessTime => 'Time';

  @override
  String get paymentSuccessMethod => 'Method';

  @override
  String get paymentSuccessVietQRMethod => 'VietQR / Bank';

  @override
  String get paymentSuccessCashMethod => 'Cash on pickup';

  @override
  String get paymentSuccessViewRoute => 'View route to store';

  @override
  String get paymentSuccessViewOrderDetails => 'View order details';

  @override
  String get stopoverDetailsTitle => 'STOPOVER ORDER DETAILS';

  @override
  String stopoverOrderCode(String orderCode) {
    return 'Order #$orderCode';
  }

  @override
  String get stopoverLeg1ToStore => 'Leg 1: To Restaurant';

  @override
  String get stopoverLeg2ToDestination => 'Leg 2: To Destination';

  @override
  String stopoverPickupScheduled(String time) {
    return 'Pickup: $time';
  }

  @override
  String get stopoverReturnOriginalRoute => 'Return to original route';

  @override
  String get stopoverCompleteTrip => 'Complete trip';

  @override
  String get stopoverPickedUpContinue => 'Picked up • Continue';

  @override
  String get stopoverPickedUpEnjoy => '● Picked up • Enjoy your meal!';

  @override
  String stopoverToStoreDistance(String info) {
    return 'To restaurant: $info';
  }

  @override
  String get stopoverViewDirections => 'View directions';

  @override
  String get stopoverMarkPickedUp => 'Picked up';

  @override
  String get stopoverNavigateAgain => 'Navigate to store again';

  @override
  String get stopoverComplete => 'Complete';

  @override
  String stopoverMarkerOrderBadge(String orderCode, String storeName) {
    return 'Order #$orderCode • $storeName';
  }

  @override
  String get homeLocatingTitle => 'Locating position...';

  @override
  String get homeLocatingSubtitle => 'Please wait a moment';

  @override
  String get homeTapMapABHint => 'Tap map to set route A → B';

  @override
  String recentDestinationsCount(int count) {
    return '$count recent destinations';
  }

  @override
  String get searchTypePlacePlaceholder => 'Type a place name to search...';

  @override
  String get clearText => 'Clear';

  @override
  String get stopoverSelectAtLeastOneToast =>
      'Please select at least 1 item to pre-order for pickup';

  @override
  String stopoverDetourMeters(int dist) {
    return '${dist}m detour';
  }

  @override
  String get stopoverRightOnRoute => 'Right on route';

  @override
  String stopoverPrepTime(int minutes) {
    return 'Prep ~$minutes mins';
  }

  @override
  String stopoverFoodAlongRoute(int count) {
    return 'Food along route ($count)';
  }

  @override
  String get stopoverSelectCheckHint =>
      'Check items to select • Tap for details';

  @override
  String stopoverStockLeft(int stock) {
    return '$stock left';
  }

  @override
  String get stopoverSoldOut => 'Sold out';

  @override
  String get stopoverMaxStockReached => 'Reached maximum available quantity';

  @override
  String get stopoverNoItemsSelected => 'No items selected';

  @override
  String get stopoverViewStoreMenu => 'View Store Menu';

  @override
  String get stopoverOrderPickup => 'Pre-order for Pickup';

  @override
  String get stopoverReserveTable => 'Reserve a Table';

  @override
  String get stopoverLoginRequiredCustom =>
      'Please sign in to order food for pickup along your route.';

  @override
  String get itemFreshCooked => 'Freshly cooked';

  @override
  String get itemSuspended => 'Suspended';

  @override
  String itemStockPortions(int count) {
    return '$count portions left';
  }

  @override
  String itemSoldPortions(int count) {
    return '$count sold';
  }

  @override
  String get itemOutOfStockUpper => 'SOLD OUT';

  @override
  String get itemOutOfStock => 'Sold out';

  @override
  String get itemTempOutOfStock => 'Item is temporarily out of stock';

  @override
  String itemStockLimitWarning(int count) {
    return 'Only $count items remaining in stock';
  }

  @override
  String get refundViaVietQR => 'Refund via VietQR:';

  @override
  String get changeBankAccount => 'Change Bank Acc';

  @override
  String get reportNotReceivedTitle => 'Report Not Received';

  @override
  String get reportNotReceivedDesc =>
      'If you have checked your account and still not received the money, please explain so the restaurant can investigate with the bank:';

  @override
  String get reportNotReceivedHint =>
      'E.g., It has been over 30 mins but money has not arrived, please double check FT code...';

  @override
  String get sendComplaintBtn => 'Send Complaint';

  @override
  String get complaintSentSuccess =>
      'Complaint submitted successfully. The restaurant will review with the bank!';

  @override
  String get complaintSentError => 'Error sending complaint';

  @override
  String get complaintWaitingNotice =>
      'You reported not receiving the refund. Store and Admin are verifying with the bank.';

  @override
  String cancelledOrdersBadge(int count) {
    return '$count cancelled orders';
  }

  @override
  String get noCancelledOrders => 'No cancelled orders';

  @override
  String orderRefundingBanner(String amount) {
    return 'Refunding: $amount';
  }

  @override
  String orderRefundDisputedBanner(String amount) {
    return 'Refund under dispute: $amount';
  }

  @override
  String get storeSwitchToCustomer => 'Customer View';

  @override
  String get storeLogoutAccount => 'Sign out';

  @override
  String get storeOperatingHoursTitle => 'Store Operating Hours';

  @override
  String storeTodayHours(String hours) {
    return 'Today: $hours';
  }

  @override
  String get storeViewWeek => 'View Week';

  @override
  String get storeEditProfile => 'Edit Profile';

  @override
  String get storeHoursModalTitle => 'Store Operating Schedule';

  @override
  String get dayMonday => 'Monday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayFriday => 'Friday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get itemAddBtn => 'Add';

  @override
  String get filterBestSeller => 'Popular';

  @override
  String get filterFastPrep => 'Fast prep';

  @override
  String dishesReadyToServe(int count) {
    return '$count dishes ready to serve';
  }

  @override
  String get searchDishesHint => 'Search delicious dishes...';

  @override
  String get noMatchingDishesTitle => 'No matching dishes found';

  @override
  String get noMatchingDishesSubtitle =>
      'Please try searching with different keywords';

  @override
  String itemRemainingCount(int count) {
    return '$count left';
  }

  @override
  String get storePromotions => 'Store Promotions';

  @override
  String portionsRemaining(int count) {
    return '$count portions left';
  }

  @override
  String get voucherGetCode => 'Get Code';

  @override
  String get voucherCollected => 'Saved';

  @override
  String get dishOrderNow => 'Order now';

  @override
  String get dishCustomizationPortion => 'Portion selection';

  @override
  String get dishCustomizationRequired => 'Required';

  @override
  String get dishCustomizationFree => 'Free';

  @override
  String get dishCustomizationChooseOne => 'Choose 1';

  @override
  String get dishCustomizationToppings => 'Extra toppings';

  @override
  String get dishCustomizationOptional => 'Optional';

  @override
  String get dishCustomizationChooseMultiple => 'Choose multiple';

  @override
  String get dishNoteForStore => 'Note for restaurant';

  @override
  String get dishNoteForStoreHint =>
      'Note for restaurant (e.g. less sweet, no spice...)';

  @override
  String dishSoldPortions(int count) {
    return '$count sold';
  }

  @override
  String get dishReviewsAndRatings => 'Reviews & Ratings';

  @override
  String dishReviewCount(int count) {
    return '$count reviews';
  }

  @override
  String dishReviewsBasedOn(int count) {
    return 'Based on $count actual reviews';
  }

  @override
  String get dishNoReviewsYet => 'No reviews yet';

  @override
  String dishFilterAllReviews(int count) {
    return 'All ($count)';
  }

  @override
  String dishFilterWithPhotos(int count) {
    return 'With photos ($count)';
  }

  @override
  String dishFilterFiveStar(int count) {
    return '5 stars ($count)';
  }

  @override
  String get dishFilterLatest => 'Latest';

  @override
  String get dishNoMatchingReviews => 'No matching reviews found';

  @override
  String dishViewAllReviews(int count) {
    return 'View all $count reviews';
  }

  @override
  String get dishVerifiedPurchase => 'Verified purchase';

  @override
  String dishSatisfiedPct(int pct) {
    return '$pct% Satisfied';
  }

  @override
  String get dishNotSatisfied => 'Not satisfied';

  @override
  String get dishStoreReply => 'Reply from store:';

  @override
  String get foodNameEnLabel => 'Dish Name (English)';

  @override
  String get foodNameEnHint => 'Enter dish name in English';

  @override
  String get foodDescEnLabel => 'Dish Description (English)';

  @override
  String get foodDescEnHint => 'Enter dish description in English';

  @override
  String voucherDiscountMax(int pct, String max) {
    return '$pct% off (Max $max)';
  }

  @override
  String voucherOrderFrom(String min) {
    return 'Orders from $min';
  }

  @override
  String get homeRouteFinding => 'Finding optimal route...';

  @override
  String get homeDineInSearchAlongRoute =>
      'FIND DINE-IN RESTAURANTS ALONG ROUTE';

  @override
  String get homeDineInSearchHint =>
      'Search dine-in restaurants, dishes along route...';

  @override
  String get homeUseMyLocation => 'Use my current location';

  @override
  String get homeStartPointIsGps => 'Start point is current GPS location';

  @override
  String get homeNoStoresWithin800m => 'No stores within 800m';

  @override
  String get homeDismissLater => 'Later';

  @override
  String get homeViewStoreList => 'View store list';

  @override
  String get homeViewDetourRoute => 'View detour route';
}
