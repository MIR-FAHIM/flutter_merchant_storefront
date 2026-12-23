import 'package:ecom_delivery_flutter/app/modules/claude_connect/views/claude_connect_view.dart';
import 'package:ecom_delivery_flutter/app/modules/auth/login/bindings/login_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/auth/login/views/login_view.dart';
import 'package:ecom_delivery_flutter/app/modules/auth/seller_register/bindings/seller_register_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/auth/seller_register/views/seller_register_view.dart';
import 'package:ecom_delivery_flutter/app/modules/auth/seller_register/views/seller_registration_success_view.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/bindings/cash_calculator_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/bindings/qr_kit_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/qr_kit/views/qr_kit_view.dart';
import 'package:ecom_delivery_flutter/app/modules/cash_calculator/views/cash_calculator_view.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/bindings/baki_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/views/baki_khata_screen.dart';
import 'package:ecom_delivery_flutter/app/modules/baki/views/customer_ledger_screen.dart';
import 'package:ecom_delivery_flutter/app/modules/reports/bindings/shop_cash_flow_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/reports/views/shop_cash_flow_report_screen.dart';
import 'package:ecom_delivery_flutter/app/modules/reports/views/seller_cash_flow_guide_screen.dart';
import 'package:ecom_delivery_flutter/app/modules/challenge/bindings/challenge_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/challenge/views/challenge_detail_view.dart';
import 'package:ecom_delivery_flutter/app/modules/challenge/views/challenge_list_view.dart';
import 'package:ecom_delivery_flutter/app/modules/challenge/views/create_challenge_view.dart';
import 'package:ecom_delivery_flutter/app/modules/delivery_man/bindings/delivery_man_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/delivery_man/views/delivery_man_add_view.dart';
import 'package:ecom_delivery_flutter/app/modules/delivery_man/views/delivery_man_list_view.dart';
import 'package:ecom_delivery_flutter/app/modules/home/bindings/home_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/home/views/home_view.dart';
import 'package:ecom_delivery_flutter/app/modules/notification/binding/notification_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/notification/view/notification_center_view.dart';
import 'package:ecom_delivery_flutter/app/modules/notification/view/notification_detail_views.dart';
import 'package:ecom_delivery_flutter/app/modules/order/binding/order_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/order/view/order_detail_view.dart';
import 'package:ecom_delivery_flutter/app/modules/order/view/order_view.dart';
import 'package:ecom_delivery_flutter/app/modules/product/binding/product_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/marketplace_categories_view.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/add_product/product_add_view.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/product_details_view.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/product_edit_view.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/product_list_view.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/bindings/ready_catalog_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/ready_catalog_view.dart';
import 'package:ecom_delivery_flutter/app/modules/root/bindings/root_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/root/views/root_view.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/bindings/seller_customer_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/views/seller_customer_add_view.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/views/seller_customer_detail_view.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_customers/views/seller_customer_list.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_packages/bindings/seller_packages_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_packages/views/seller_packages_view.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_store_qr/bindings/seller_store_qr_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_store_qr/views/seller_store_qr_view.dart';
import 'package:ecom_delivery_flutter/app/modules/shop_chat/bindings/shop_chat_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/shop_chat/views/chat_thread_view.dart';
import 'package:ecom_delivery_flutter/app/modules/shop_chat/views/conversation_list_view.dart';
import 'package:ecom_delivery_flutter/app/modules/splashscreen/bindings/splashscreen_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/splashscreen/views/splashscreen_view.dart';
import 'package:ecom_delivery_flutter/app/modules/webview/bindings/webview_binding.dart';
import 'package:ecom_delivery_flutter/app/modules/webview/views/webview_view.dart';
import 'package:get/get.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASHSCREEN;
  // static const INITIAL = Routes.Test;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.ROOT,
      page: () => RootView(),
      binding: RootBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_REGISTER,
      page: () => const SellerRegisterView(),
      binding: SellerRegisterBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_REGISTER_SUCCESS,
      page: () => const SellerRegistrationSuccessView(),
    ),
    GetPage(
      name: _Paths.SPLASHSCREEN,
      page: () => SplashscreenView(),
      binding: SplashscreenBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_LIST,
      page: () => ProductListView(),
      binding: ProductBinding(),
    ),

    GetPage(
      name: _Paths.SELLER_CUSTOMER_ADD,
      page: () => SellerCustomerAddView(),
      binding: SellerCustomerBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_CUSTOMER_LIST_VIEW,
      page: () => const SellerCustomerListView(),
      binding: SellerCustomerBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_CUSTOMER_DETAIL,
      page: () => const SellerCustomerDetailView(),
      binding: SellerCustomerBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_DETAILS,
      page: () => ProductDetailsView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_EDIT,
      page: () => ProductEditView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: _Paths.PRODUCT_ADD,
      page: () => const ProductAddView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: _Paths.CLAUDE_CONNECT,
      page: () => const ClaudeConnectView(),
    ),
    GetPage(
      name: _Paths.READY_CATALOG,
      page: () => const ReadyCatalogView(),
      binding: ReadyCatalogBinding(),
    ),
    GetPage(
      name: _Paths.MARKETPLACE_CATEGORIES,
      page: () => const MarketplaceCategoriesView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: _Paths.ORDER_SHOP_DETAIL,
      page: () => OrderDetailView(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: _Paths.ORDER_SHOP_LIST,
      page: () => OrderListView(),
      binding: OrderBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_STORE_QR,
      page: () => const SellerStoreQrView(),
      binding: SellerStoreQrBinding(),
    ),
    GetPage(
      name: _Paths.ORDER_NOTIFICATION,
      page: () => const OrderNotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: _Paths.GENERAL_NOTIFICATION,
      page: () => const GeneralNotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFICATIONVIEW,
      page: () => const NotificationCenterView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: _Paths.SELLER_PACKAGES,
      page: () => const SellerPackagesView(),
      binding: SellerPackagesBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_CHAT_CONVERSATIONS,
      page: () => const ConversationListView(),
      binding: ShopChatBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_CHAT_THREAD,
      page: () => const ChatThreadView(),
      binding: ShopChatBinding(),
    ),
    GetPage(
      name: _Paths.WEBVIEW,
      page: () => WebviewView(),
      binding: WebviewBinding(),
    ),
    GetPage(
      name: _Paths.DELIVERY_MAN_ADD,
      page: () => const DeliveryManAddView(),
      binding: DeliveryManBinding(),
    ),
    GetPage(
      name: _Paths.DELIVERY_MAN_LIST,
      page: () => const DeliveryManListView(),
      binding: DeliveryManBinding(),
    ),
    GetPage(
      name: _Paths.BAKI_KHATA,
      page: () => const BakiKhataScreen(),
      binding: BakiBinding(),
    ),
    GetPage(
      name: _Paths.CUSTOMER_LEDGER,
      page: () => const CustomerLedgerScreen(),
      binding: BakiBinding(),
    ),
    GetPage(
      name: _Paths.SHOP_CASH_FLOW_REPORT,
      page: () => const ShopCashFlowReportScreen(),
      binding: ShopCashFlowBinding(),
    ),
    GetPage(
      name: _Paths.CASH_CALCULATOR,
      page: () => const CashCalculatorView(),
      binding: CashCalculatorBinding(),
    ),
    GetPage(
      name: _Paths.QR_KIT,
      page: () => const QrKitView(),
      binding: QrKitBinding(),
    ),
    GetPage(
      name: _Paths.CASH_FLOW_GUIDE,
      page: () => const SellerCashFlowGuideScreen(),
      binding: ShopCashFlowBinding(),
    ),
    GetPage(
      name: _Paths.CHALLENGES_LIST,
      page: () => const ChallengeListView(),
      binding: ChallengeBinding(),
    ),
    GetPage(
      name: _Paths.CHALLENGE_CREATE,
      page: () => const CreateChallengeView(),
      binding: ChallengeBinding(),
    ),
    GetPage(
      name: _Paths.CHALLENGE_DETAILS,
      page: () => const ChallengeDetailView(),
      binding: ChallengeBinding(),
    ),
  ];
}



