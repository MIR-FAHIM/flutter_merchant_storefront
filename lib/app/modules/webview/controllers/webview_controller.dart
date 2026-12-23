import 'dart:async';

import 'package:ecom_delivery_flutter/app/api_providers/api_manager.dart';
import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';
import 'package:ecom_delivery_flutter/app/modules/seller_packages/views/subscription_success_view.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

enum MerchantPaymentResult { checking, success, pending, failed }

class WebviewController extends GetxController {
  InAppWebViewController? inAppWebViewController;
  final paymentUrl = ''.obs;
  final title = ''.obs;
  final progress = 0.0.obs;
  final isLoaded = false.obs;
  final hasDetectedSuccess = false.obs;
  final merchantResult = Rxn<MerchantPaymentResult>();
  int? _merchantPaymentId;
  String? _merchantCallbackStatus;

  /// Optional texts for the success screen (defaults are for packages).
  String? successTitle;
  String? successMessage;

  bool get usesMerchantReturn => _merchantPaymentId != null;

  @override
  void onInit() {
    final arguments = Get.arguments is Map ? Get.arguments as Map : {};
    paymentUrl.value = arguments['paymentURL']?.toString() ?? '';
    title.value = arguments['title']?.toString() ?? 'Payment';
    _merchantPaymentId =
        int.tryParse(arguments['merchantPaymentId']?.toString() ?? '');
    successTitle = arguments['successTitle']?.toString();
    successMessage = arguments['successMessage']?.toString();
    super.onInit();
  }

  Future<void> handleVisitedUrl(String? url) async {
    if (usesMerchantReturn) {
      handleMerchantReturn(url);
      return;
    }
    if (url == null || hasDetectedSuccess.value) return;

    final normalized = url.toLowerCase();
    final hasSuccessMarker = _successMarkers.any(normalized.contains);

    if (hasSuccessMarker) {
      hasDetectedSuccess.value = true;
      Get.off(() => SubscriptionSuccessView(
            title: successTitle,
            message: successMessage,
          ));
    }
  }

  bool handleMerchantReturn(String? url) {
    final paymentId = _merchantPaymentId;
    final target = Uri.tryParse(url ?? '');
    final expected = Uri.parse(
        '${ApiClient.baseUrl}/api/payments/sslcommerz/merchant-return');
    if (paymentId == null ||
        target == null ||
        target.scheme != 'https' ||
        target.host.isEmpty ||
        target.userInfo.isNotEmpty ||
        target.origin != expected.origin ||
        target.path != expected.path ||
        target.queryParameters['payment_id'] != paymentId.toString()) {
      return false;
    }

    if (merchantResult.value == null) {
      _merchantCallbackStatus = target.queryParameters['status'];
      unawaited(refreshMerchantPayment());
    }
    return true;
  }

  Future<void> refreshMerchantPayment() async {
    final paymentId = _merchantPaymentId;
    if (paymentId == null ||
        merchantResult.value == MerchantPaymentResult.checking) {
      return;
    }

    merchantResult.value = MerchantPaymentResult.checking;
    var next = MerchantPaymentResult.pending;
    try {
      final response = await APIManager().getWithHeaderStatus(
        '${ApiClient.baseUrl}/api/payments/online/$paymentId/status',
        {},
      ).timeout(const Duration(seconds: 12));
      if (isClosed) return;
      final body = response['body'];
      final data = body is Map ? body['data'] : null;
      if (response['status_code'] == 200 &&
          data is Map &&
          data['payment_id'].toString() == paymentId.toString()) {
        final status = data['status'];
        if (status == 'success') {
          next = MerchantPaymentResult.success;
        } else if (data['under_review'] != true) {
          if (status == 'cancelled' || _merchantCallbackStatus == 'cancelled') {
            if (Get.currentRoute == Routes.WEBVIEW) {
              Get.back();
              return;
            }
          }
          if (status == 'failed' || _merchantCallbackStatus == 'failed') {
            next = MerchantPaymentResult.failed;
          }
        }
      }
    } catch (_) {
      // Keep an unverified payment pending so the merchant can check again.
    }
    if (!isClosed) merchantResult.value = next;
  }

  Future<bool> handleBack() async {
    if (merchantResult.value != null) return true;
    final webView = inAppWebViewController;
    if (webView != null && await webView.canGoBack()) {
      await webView.goBack();
      return false;
    }
    return true;
  }

  void setWebViewController(InAppWebViewController controller) {
    inAppWebViewController = controller;
  }

  static const List<String> _successMarkers = [
    'success',
    'successful',
    'payment_success',
    'paid',
    'completed',
    'status=success',
    'status=completed',
    'txn_status=success',
  ];
}
