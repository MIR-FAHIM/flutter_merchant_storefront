import 'package:ecom_delivery_flutter/app/models/dashboard_model.dart';
import 'package:ecom_delivery_flutter/app/models/delivery/delivery_report.dart';
import 'package:ecom_delivery_flutter/app/models/profile_model.dart';

import 'package:ecom_delivery_flutter/app/repositories/auth_repositories.dart';
import 'package:ecom_delivery_flutter/app/repositories/delivery_rep.dart';
import 'package:ecom_delivery_flutter/app/modules/shop_chat/repositories/shop_chat_repository.dart';
import 'package:ecom_delivery_flutter/app/repositories/product_rep.dart';
import 'package:ecom_delivery_flutter/app/repositories/shop_branding_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:ecom_delivery_flutter/app/modules/settings/controllers/language_controller.dart';

import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:ecom_delivery_flutter/app/services/auth_service.dart';
import 'package:ecom_delivery_flutter/common/ui.dart';
import 'package:ecom_delivery_flutter/main.dart';
import 'package:ecom_delivery_flutter/service/shared_pref.dart';

class HomeController extends GetxController {
  //TODO: Implement HomeController

  final balance = '0.0'.obs;
  final phoneController = TextEditingController().obs;
  final outletNameController = TextEditingController().obs;
  final ownerController = TextEditingController().obs;
  final addressController = TextEditingController().obs;
  final status = false.obs;
  final packageName = "".obs;

  final packageLoad = false.obs;
  final hideChatBox = false.obs;

  final userID = 0.obs;
  final shopID = 0.obs;
  final deliveryReport = DeliveryReportModel().obs;
  final dashboardReport = DashboardModel().obs;
  final box = GetStorage().obs;
  final contactsResult = <Contact>[].obs;
  final profileData = ProfileData().obs;
  final isUploadingLogo = false.obs;
  final isUploadingBanner = false.obs;
  final unreadChatCount = 0.obs;
  final isUnreadChatCountLoading = false.obs;
  final shopSummary = Rxn<ShopSummary>();
  final isShopSummaryLoading = false.obs;
  final shopSummaryError = ''.obs;
  final shopOrderReport = Rxn<ShopOrderSimpleReport>();
  final isShopOrderReportLoading = false.obs;
  final shopOrderReportError = ''.obs;
  String get shopOrderReportErrorText => shopOrderReportError.value;
  final shopProductLimitReport = Rxn<ShopProductLimitReport>();
  final isShopProductLimitReportLoading = false.obs;
  final shopProductLimitReportError = ''.obs;
  String get shopProductLimitReportErrorText =>
      shopProductLimitReportError.value;

  final ShopChatRepository _shopChatRepository = ShopChatRepository();

  @override
  Future<void> onInit() async {
    final currentUser = Get.find<AuthService>().currentUser.value.data!.user!;
    userID.value = currentUser.id!;
    shopID.value = currentUser.shop?.id ?? userID.value;
    getProfile();
    refreshUnreadCount();
    reportDashboardShopController();
    refreshShopSummary();
    refreshShopOrderReport();
    refreshShopProductLimitReport();

    super.onInit();
    print('HomeController.onInit');
  }

  Future refreshHome() async {}

  Future<void> refreshUnreadCount() async {


    if (isUnreadChatCountLoading.value) return;

    isUnreadChatCountLoading.value = true;
    try {

      unreadChatCount.value = await _shopChatRepository.fetchUnreadCount();

    } catch (error) {
      debugPrint('refreshUnreadCount error: $error');
    } finally {
      isUnreadChatCountLoading.value = false;
    }
  }

  Future<void> refreshShopSummary({String period = 'daily'}) async {
    if (isShopSummaryLoading.value) return;

    isShopSummaryLoading.value = true;
    shopSummaryError.value = '';
    try {
      final response = await DeliveryRepository().reportShopDashboardSummary(
        shopID: shopID.value.toString(),
        period: period,
      );
      if (response['status_code'] != 200) {
        throw Exception('Unable to load shop summary');
      }

      final body = response['body'];
      final data = body is Map ? body['data'] : null;
      if (data is! Map) throw Exception('Invalid shop summary response');
      shopSummary.value = ShopSummary.fromJson(Map<String, dynamic>.from(data));
    } catch (error) {
      shopSummaryError.value = error.toString();
      debugPrint('refreshShopSummary error: $error');
    } finally {
      isShopSummaryLoading.value = false;
    }
  }

  Future<void> refreshShopOrderReport() async {
    if (isShopOrderReportLoading.value) return;

    isShopOrderReportLoading.value = true;
    shopOrderReportError.value = '';
    try {
      final response = await DeliveryRepository().reportShopOrders(
        shopID: shopID.value.toString(),
      );
      if (response['status_code'] != 200) {
        throw Exception('Unable to load order report');
      }

      final body = response['body'];
      final data = body is Map ? body['data'] : null;
      if (data is! Map) throw Exception('Invalid order report response');
      shopOrderReport.value = ShopOrderSimpleReport.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (error) {
      shopOrderReportError.value = error.toString();
      debugPrint('refreshShopOrderReport error: $error');
    } finally {
      isShopOrderReportLoading.value = false;
    }
  }

  Future<void> refreshShopProductLimitReport() async {
    if (isShopProductLimitReportLoading.value) return;

    isShopProductLimitReportLoading.value = true;
    shopProductLimitReportError.value = '';
    try {
      final response = await ProductRepository().fetchProductLimitReport(
        shopId: shopID.value.toString(),
      );
      if (response['status_code'] != 200) {
        throw Exception('Unable to load product report');
      }

      final body = response['body'];
      final data = body is Map ? body['data'] : null;
      if (data is! Map) throw Exception('Invalid product report response');
      shopProductLimitReport.value = ShopProductLimitReport.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (error) {
      shopProductLimitReportError.value = error.toString();
      debugPrint('refreshShopProductLimitReport error: $error');
    } finally {
      isShopProductLimitReportLoading.value = false;
    }
  }

  @override
  void onReady() {
    // TODO: implement onReady

    super.onReady();
  }

  /// Picks a photo and saves it as the shop's profile picture (logo) or
  /// cover photo (banner), then reloads the profile to show it.
  Future<void> changeShopPhoto({
    required bool cover,
    required ImageSource source,
  }) async {
    final storeId = profileData.value.shop?.id?.toString() ?? '';
    if (storeId.isEmpty) {
      Get.snackbar('দোকান পাওয়া যায়নি', 'প্রোফাইল রিফ্রেশ করে আবার চেষ্টা করুন।',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final busy = cover ? isUploadingBanner : isUploadingLogo;
    if (busy.value) return;

    final XFile? image = await ImagePicker().pickImage(
      source: source,
      // Phone photos are huge; this keeps uploads fast and under 5 MB.
      maxWidth: cover ? 1600 : 800,
      maxHeight: cover ? 900 : 800,
      imageQuality: 85,
    );
    if (image == null) return;

    busy.value = true;
    try {
      final response = await ShopBrandingRepository().uploadPhoto(
        storeId: storeId,
        image: image,
        cover: cover,
      );
      final status = response['status_code'] is int ? response['status_code'] as int : 500;
      final body = response['body'];
      final ok = status >= 200 && status < 300 && body is Map && body['status'] == 'success';

      if (ok) {
        getProfile();
        Get.snackbar(
          'সফল',
          cover ? 'কভার ফটো পরিবর্তন হয়েছে' : 'প্রোফাইল ছবি পরিবর্তন হয়েছে',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        var message = 'ছবি আপলোড করা যায়নি। আবার চেষ্টা করুন।';
        if (body is Map) {
          final errors = body['errors'];
          if (errors is Map && errors.isNotEmpty) {
            final first = errors.values.first;
            message = first is List && first.isNotEmpty ? first.first.toString() : first.toString();
          } else if (body['message'] != null) {
            message = body['message'].toString();
          }
        }
        Get.snackbar('আপলোড ব্যর্থ', message, snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('আপলোড ব্যর্থ', 'ইন্টারনেট সংযোগ দেখে আবার চেষ্টা করুন।',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      busy.value = false;
    }
  }

  getProfile() {
    AuthRepository().getSellerProfile(userID.value.toString()).then((e) {
      print("profile data is $e");
      if (e['status'] == 'success') {
        ProfileModel model = ProfileModel.fromJson(e);
        profileData.value = model.data!;
        print("profile data name is ${profileData.value.name}");
      } else if (e['message'] == "Invalid app token") {
        Get.find<AuthService>().removeCurrentUser();

        Get.toNamed(Routes.SPLASHSCREEN);
      }
    });
  }

  reportDeliveryController() {
    DeliveryRepository().reportDelivery(userID.value.toString()).then((e) {
      print("reportDelivery data is $e");

      try {
        if (e['status'] == 'success') {
          DeliveryReportModel model = DeliveryReportModel.fromJson(e);
          deliveryReport.value = model;
        }
      } catch (err) {

      } finally {

      }
    });
  }

  reportDashboardShopController() {
    DeliveryRepository().reportShopDashboard(userID.value.toString()).then((e) {
      print("reportDelivery data is $e");

      try {
        if (e['status'] == 'success') {
          DashboardModel model = DashboardModel.fromJson(e);
          dashboardReport.value = model;
        }
      } catch (err) {

      } finally {

      }
    });
  }
}
