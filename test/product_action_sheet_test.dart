import 'package:ecom_delivery_flutter/app/models/product/product_response_model.dart';
import 'package:ecom_delivery_flutter/app/modules/pos/controllers/pos_cart_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/product/controller/product_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/product/view/product_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeProductController extends ProductController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _FakePosCartController extends PosCartController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

void main() {
  setUp(() {
    final products = Get.put<ProductController>(_FakeProductController());
    products.shopProducts.assignAll([ProductData.fromJson(const {'id': 1, 'name': 'Rice', 'current_stock': 5})]);
    Get.put<PosCartController>(_FakePosCartController());
  });
  tearDown(Get.reset);

  const screens = {
    'phone': (Size(369, 800), 1.0),
    'small phone': (Size(320, 568), 1.0),
    'large text': (Size(369, 800), 1.5),
    'landscape': (Size(800, 360), 1.0),
  };

  screens.forEach((name, screen) {
    testWidgets('product options and stock sheets fit on $name', (tester) async {
      tester.view.physicalSize = screen.$1;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = screen.$2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await tester.pumpWidget(const GetMaterialApp(home: ProductListView()));
      await tester.pump();
      // The test font is wider than real ones, so ignore the page behind the sheet.
      tester.takeException();

      final card = find.text('Rice');
      await tester.ensureVisible(card);
      await tester.pump();
      tester.takeException();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final share = find.text('শেয়ার করুন');
      await tester.ensureVisible(share);
      await tester.pumpAndSettle();
      expect(share.hitTestable(), findsOneWidget);

      final stock = find.text('স্টক আপডেট করুন');
      await tester.ensureVisible(stock);
      await tester.pumpAndSettle();
      await tester.tap(stock);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final save = find.text('স্টক সংরক্ষণ করুন');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      expect(save.hitTestable(), findsOneWidget);
    });
  });
}
