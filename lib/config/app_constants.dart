class AppConstants {
  static const String baseUrl = 'https://qwafily.com/api';

  static String sendOTP = '$baseUrl/seller/send-otp';
  static String verifyOTP = '$baseUrl/seller/verify-otp';
  static String signUp = '$baseUrl/seller/registration';
  static String login = '$baseUrl/seller/login';
  static String forgotPassword = '$baseUrl/seller/forgot-password';
  static String checkUserStatus = '$baseUrl/seller/check-user-status';
  static String orders = '$baseUrl/seller/orders';
  static String updateOrderStatus = '$baseUrl/seller/orders/status-update';
  static String getOrderDetails = '$baseUrl/seller/orders/details';
  static String walletDetails = '$baseUrl/seller/wallet';
  static String walletHistory = '$baseUrl/seller/wallet/history';
  static String withdrawWallet = '$baseUrl/seller/wallet/withdraw';
  static String profileDetails = '$baseUrl/seller/details';
  static String updateUserInfo = '$baseUrl/seller/user-update';
  static String updateShopInfo = '$baseUrl/seller/shop-update';
  static String updateShopSettings = '$baseUrl/seller/shop-setting-update';
  static String toggleShopStatus = '$baseUrl/seller/shop/toggle-status';
  static String ownerPinStatus = '$baseUrl/seller/owner-pin/status';
  static String ownerPinVerify = '$baseUrl/seller/owner-pin/verify';
  static String ownerPinSet = '$baseUrl/seller/owner-pin/set';
  static String supportTickets = '$baseUrl/seller/support-tickets';
  static String createSupportTicket = '$baseUrl/seller/support-ticket';
  static String showSupportTicket = '$baseUrl/seller/support-ticket/show';
  static String supportTicketMessages = '$baseUrl/seller/support-ticket-messages';
  static String sendSupportTicketMessage = '$baseUrl/seller/support-ticket-message';
  static String ticketIssueTypes = '$baseUrl/seller/ticket-issue-types';
  static String banners = '$baseUrl/seller/banners';
  static String updateBanner = '$baseUrl/seller/banners/update';
  static String addNewBanner = '$baseUrl/seller/banners/store';
  static String productMetaData = '$baseUrl/seller/product/create-data';
  static String publicCategories = '$baseUrl/categories';
  static String fileManagerUpload = '$baseUrl/seller/filemanager/image-upload';
  static String subCategories = '$baseUrl/sub-categories';
  static String addProduct = '$baseUrl/seller/product/store';
  static String getProducts = '$baseUrl/seller/products';
  static String getProductDetails = '$baseUrl/seller/product';
  static String updateProduct = '$baseUrl/seller/product';
  static String toggleActiveStatus = '$baseUrl/seller/product/status/toggle';
  static String exportProducts = '$baseUrl/seller/products/export';
  static String productTemplate = '$baseUrl/seller/products/template';
  static String importProducts = '$baseUrl/seller/products/import';
  static String checkPhoneAndEmail = '$baseUrl/seller/check-email-phone';
  static String updateLocale = '$baseUrl/seller/update-locale';
  static String reports = '$baseUrl/seller/reports';
  static String master = '$baseUrl/master';
  static const String storeMessage = '$baseUrl/seller/store-message';
  static const String getMessage = '$baseUrl/seller/get-message';
  static const String sendMessage = '$baseUrl/seller/send-message';
  static const String getUserList = '$baseUrl/seller/get-users';
  static const String unreadMessage = '$baseUrl/seller/unread-messages';

  // Hive constants
  // Box Names
  static const String appSettingsBox = 'qwafily_seller_appSettings';
  static const String authBox = 'qwafily_seller_authBox';
  static const String userBox = 'qwafily_seller_userBox';
  static const String cartModelBox = 'qwafily_seller_cart_box';

  // Settings Variable Names
  static const String firstOpen = 'firstOpen';
  static const String appLocal = 'appLocal';
  static const String isDarkTheme = 'isDarkTheme';
  static const String phone = 'phone';
  static const String primaryColor = 'primaryColor';
  static const String deliveryChargeKey = 'deliveryCharge';
  static const String estimatedDeliveryMinutesKey = 'estimatedDeliveryMinutes';
  static const String minDeliveryMinutesKey = 'minDeliveryMinutes';
  static const String maxDeliveryMinutesKey = 'maxDeliveryMinutes';
  static const String completedDeliveryOrderIds = 'completedDeliveryOrderIds';
  static const String activeDeliveryOrderIdKey = 'activeDeliveryOrderId';

  // Auth Variable Names
  static const String authToken = 'token';

  // User Variable Names
  static const String userData = 'userData';
  static const String storeData = 'storeData';
  static const String cartData = 'cartData';
  static const String defaultAddress = 'defaultAddress';

  // Saudi Arabia Fixed Defaults
  static const String defaultCountryCode = 'SA';
  static const String defaultPhoneCode = '+966';
  static const String appName = 'Qawafil Partner';

  static String appCurrency = 'SAR';
  static String appServiceName = 'Qawafil Partner';

  static String pusherApiKey = 'a3cbadc04a202a7746fc';
  static String pusherCluster = 'mt1';
}
