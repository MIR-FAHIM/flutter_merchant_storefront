import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

import '../../seller_packages/views/subscription_success_view.dart';
import '../controllers/webview_controller.dart';

class WebviewView extends GetView<WebviewController> {
  const WebviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: controller.handleBack,
      child: SafeArea(
        top: false,
        child: Scaffold(
          appBar: AppBar(
            title: Obx(
              () => Text(
                controller.title.value,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ),
          body: Stack(
            children: [
              InAppWebView(
                key: GlobalKey(),
                initialSettings: InAppWebViewSettings(
                  transparentBackground: true,
                  useShouldOverrideUrlLoading: controller.usesMerchantReturn,
                ),
                initialUrlRequest: URLRequest(
                  url: WebUri(controller.paymentUrl.value),
                ),
                onWebViewCreated: (InAppWebViewController webController) {
                  controller.setWebViewController(webController);
                },
                shouldOverrideUrlLoading: (webController, action) async {
                  final request = action.request;
                  if (action.isForMainFrame == true &&
                      (request.method ?? 'GET').toUpperCase() == 'GET' &&
                      controller
                          .handleMerchantReturn(request.url?.toString())) {
                    return NavigationActionPolicy.CANCEL;
                  }
                  return NavigationActionPolicy.ALLOW;
                },
                onLoadStop: (webController, uri) {
                  if (controller.usesMerchantReturn) {
                    controller.handleMerchantReturn(uri?.toString());
                  }
                },
                onProgressChanged:
                    (InAppWebViewController webController, int progress) {
                  controller.progress.value = progress / 100;
                },
                onUpdateVisitedHistory: (
                  InAppWebViewController webController,
                  WebUri? uri,
                  bool? androidIsReload,
                ) {
                  controller.handleVisitedUrl(uri?.toString());
                },
              ),
              Obx(
                () => controller.progress.value < 1
                    ? LinearProgressIndicator(value: controller.progress.value)
                    : const SizedBox(),
              ),
              Obx(() {
                final result = controller.merchantResult.value;
                if (result == null) return const SizedBox.shrink();

                return Positioned.fill(
                  child: result == MerchantPaymentResult.success
                      ? SubscriptionSuccessView(
                          onReturn: () => Get.back(),
                          title: controller.successTitle,
                          message: controller.successMessage,
                        )
                      : _MerchantReturnView(
                          result: result,
                          onRefresh: controller.refreshMerchantPayment,
                        ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _MerchantReturnView extends StatelessWidget {
  const _MerchantReturnView({required this.result, required this.onRefresh});

  final MerchantPaymentResult result;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final checking = result == MerchantPaymentResult.checking;
    final pending = result == MerchantPaymentResult.pending;
    final title = checking
        ? 'Checking payment'
        : pending
            ? 'Payment confirmation pending'
            : 'Payment could not be completed';

    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (checking) const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center),
              if (pending)
                TextButton(
                  onPressed: onRefresh,
                  child: const Text('Check payment status'),
                ),
              if (!checking)
                FilledButton(
                  onPressed: () => Get.back(),
                  child: const Text('Back to Packages'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
