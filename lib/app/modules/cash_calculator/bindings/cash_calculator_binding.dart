import 'package:ecom_delivery_flutter/app/modules/cash_calculator/controllers/cash_calculator_controller.dart';
import 'package:get/get.dart';

class CashCalculatorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CashCalculatorController>(() => CashCalculatorController());
  }
}
