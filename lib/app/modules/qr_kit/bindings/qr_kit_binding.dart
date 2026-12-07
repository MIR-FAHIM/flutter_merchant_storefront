import 'package:ecom_delivery_flutter/app/modules/qr_kit/controllers/qr_kit_controller.dart';
import 'package:get/get.dart';

class QrKitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QrKitController>(() => QrKitController());
  }
}
