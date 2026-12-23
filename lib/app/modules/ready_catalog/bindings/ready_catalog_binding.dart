import 'package:ecom_delivery_flutter/app/modules/ready_catalog/controllers/ready_catalog_controller.dart';
import 'package:get/get.dart';

class ReadyCatalogBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReadyCatalogController>(() => ReadyCatalogController());
  }
}
