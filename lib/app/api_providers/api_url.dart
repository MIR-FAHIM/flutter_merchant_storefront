import 'package:ecom_delivery_flutter/app/api_providers/company_data.dart';

class ApiClient {
  static const String baseUrl = CompanyData.baseUrl;

  // Claude connector
  static const String claudeConnector = '$baseUrl/api/mcp';
  static const String claudeConnectorsPage =
      'https://claude.ai/customize/connectors';
  static const String claudeChat = 'https://claude.ai/new';

  static const String login = '$baseUrl/api/auth/login-seller';
  static const String sellerLogin = '$baseUrl/api/auth/login-seller';
  static const String createSeller = '$baseUrl/api/users/create-seller';

  // locations
  static const String divisions = '$baseUrl/api/locations/divisions';
  static String districtsByDivision(dynamic divisionId) =>
      '$baseUrl/api/locations/districts/$divisionId';
  static String upazilasByDistrict(dynamic districtId) =>
      '$baseUrl/api/locations/upazilas/$districtId';
  static const String changeNotificationStatus =
      '$baseUrl/api/appapi/myNotifications/changeStatus';

  static const String getProfile = '$baseUrl/api/users/details/';
  static const String sellerProfile = '$baseUrl/api/users/seller-profile/';

  // delivery
  static const String addDeliveryMan = '$baseUrl/api/users/add-delivery-man';
  static const String deliveryMenShop = '$baseUrl/api/delivery-men/shop/';
  static const String deliveryMenList = '$baseUrl/api/delivery-men/list';
  static const String allDelivery = '$baseUrl/api/deliveries/all/';
  static const String completedAllDelivery = '$baseUrl/api/deliveries/completed/';
  static const String deliveredDelivery = '$baseUrl/api/deliveries/delivered/';
  static const String assignedDelivery = '$baseUrl/api/deliveries/assigned/';
  static const String reportDelivery = '$baseUrl/api/deliveries/report/';
  static const String orderDetail = '$baseUrl/api/orders/details/';
  static const String orderStatusList = '$baseUrl/api/orders/orderstatus';
  static const String changeOrderStatus = '$baseUrl/api/orders/status/';
  static String pendingOrderCount(dynamic shopId) =>
      '$baseUrl/api/orders/pending-count/$shopId';

  //shop
  static const String shopDashboard = '$baseUrl/api/reports/shop/';
  static const String shopDashboardSummary = shopDashboard;
  static const String sellerShopList = '$baseUrl/api/shops/list';
  static const String sellerCustomerPreferences =
      '$baseUrl/api/customer-preferences-store';
  static const String shopProductLimitReport = '$baseUrl/api/shops/';
  static const String shopProductList = '$baseUrl/api/shops/products/';
  static const String sellerStoreProductList = '$baseUrl/api/seller/stores/';
  static const String sellerStoreCategories = '$baseUrl/api/seller/stores/';
  static String readyCatalog(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/product-catalog';
  static String readyCatalogInfo(String storeId) =>
      '${readyCatalog(storeId)}/info';
  static String addFromReadyCatalog(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/products/add-from-catalog';
  static const String brandsList = '$baseUrl/api/brands/list';
  static const String productCreate = '$baseUrl/api/products/create';
  static const String productImagesUpload =
      '$baseUrl/api/products/images/upload/';
  static const String productDetails = '$baseUrl/api/products/details/';
  static const String productUpdate = '$baseUrl/api/products/update/';
  static const String publicStoreCategories = '$baseUrl/api/public/stores/';
  static const String publicStoreProducts = '$baseUrl/api/products/list';
  static const String publicStoreFeaturedProducts = '$baseUrl/api/products/list/featured';
  static const String publicStoreTodayDealProducts = '$baseUrl/api/products/list/today-deal';
  static String storeOrderList(dynamic storeId) =>
      '$baseUrl/api/orders/store/$storeId/list';
  static const String shopOrderList = '$baseUrl/api/orders/shop/';
  static const String shopUserOrders = '$baseUrl/api/orders/user-orders-by-shop';
  static const String shopOrderReport = '$baseUrl/api/orders/shop/';
  static const String subscriptionPackages =
      '$baseUrl/api/subscription-packages';
  static const String stores = '$baseUrl/api/stores/';
  static String storeQrAppUrl(String storeId) => '$baseUrl/api/stores/$storeId/qr/app';

  static const String orderDetails = '$baseUrl/api/orders/details/';
  static const String chatBase = '$baseUrl/api/chat';
  static const String chatConversations = '$chatBase/conversations';
  static const String chatUnreadCount = '$chatBase/unread-count';
  static const String chatMessages = '$chatBase/messages/';
  static const String messageReadBase = '$chatBase/messages/';
  static const String conversationReadBase = '$chatBase/conversations/';


  // Notifications
  static const String notifications = '$baseUrl/api/notifications';
  static const String notificationUnreadCount =
      '$baseUrl/api/notifications/unread-count';
  static const String notificationOrders = '$baseUrl/api/notifications/orders/';
  static const String notificationRead = '$baseUrl/api/notifications/';
  static const String notificationReadAll =
      '$baseUrl/api/notifications/read-all';

  // POS Multi-Counter
  static String posCart(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart';
  static String posCartAddItem(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/items/add';
  static String posCartUpdateItem(String storeId, int itemId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/items/update/$itemId';
  static String posCartRemoveItem(String storeId, int itemId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/items/remove/$itemId';
  static String posCartHold(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/hold';
  static String posCartHeldList(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/held-list';
  static String posCartResume(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/resume';
  static String posCartCheckout(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/pos/cart/checkout';

  // Baki Khata & Due Management
  static String bakiSummary(String storeId, {String? search}) =>
      '$baseUrl/api/seller/stores/$storeId/baki/summary${search != null && search.trim().isNotEmpty ? '?search=${Uri.encodeComponent(search.trim())}' : ''}';
  static String customerLedger(String storeId, int customerId, {int page = 1}) =>
      '$baseUrl/api/seller/stores/$storeId/baki/customer/$customerId?page=$page';
  static String bakiCollect(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/baki/collect';
  static String shopBranding(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/branding';
  static String qrKit(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/qr-kit';
  static String qrKitOrders(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/qr-kit/orders';
  static String bakiMarkOrder(String storeId, dynamic orderId) =>
      '$baseUrl/api/seller/stores/$storeId/baki/orders/$orderId/mark';
  static String bakiQuickAdd(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/baki/quick-add';

  // Shop Cash Flow & Financial Ledger Report
  static String shopFinancialSummary(
    String storeId, {
    String? period,
    String? from,
    String? to,
  }) {
    final queryParams = <String, String>{};
    if (period != null && period.isNotEmpty) queryParams['period'] = period;
    if (from != null && from.isNotEmpty) queryParams['from'] = from;
    if (to != null && to.isNotEmpty) queryParams['to'] = to;

    final queryString = queryParams.isNotEmpty
        ? '?${Uri(queryParameters: queryParams).query}'
        : '';
    return '$baseUrl/api/seller/stores/$storeId/reports/summary$queryString';
  }

  // Cash Logs Quick Actions
  static String cashLogOpening(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/opening';
  static String cashLogQuickCash(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/quick-cash';
  static String cashLogExpense(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/expense';
  static String cashLogAdjustDrawer(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/adjust-drawer';
  static String cashLogWithdrawal(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/withdrawal';
  static String cashLogDeposit(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/deposit';
  static String cashLogClosing(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/closing';
  static String cashLogCarryForward(String storeId) =>
      '$baseUrl/api/seller/stores/$storeId/cash-logs/carry-forward';

  // Seller Challenges & Reward Races
  static String sellerChallenges(dynamic shopId) =>
      '$baseUrl/api/seller/challenges?shop_id=$shopId';
  static const String createSellerChallenge = '$baseUrl/api/seller/challenges';
  static String challengeStatistics(dynamic challengeId) =>
      '$baseUrl/api/seller/challenges/$challengeId/statistics';
  static String challengeParticipants(
    dynamic challengeId, {
    int page = 1,
    int perPage = 20,
  }) =>
      '$baseUrl/api/seller/challenges/$challengeId/participants?page=$page&per_page=$perPage';
  static String deleteSellerChallenge(dynamic challengeId) =>
      '$baseUrl/api/seller/challenges/$challengeId';
  static String toggleSellerChallengeStatus(dynamic challengeId) =>
      '$baseUrl/api/seller/challenges/$challengeId/status';
}
