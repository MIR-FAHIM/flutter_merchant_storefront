import 'package:ecom_delivery_flutter/app/modules/ready_catalog/controllers/ready_catalog_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/models/ready_catalog_models.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/ready_catalog_review_view.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/ready_catalog_view.dart';
import 'package:ecom_delivery_flutter/app/modules/ready_catalog/views/widgets/catalog_widgets.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeController extends ReadyCatalogController {
  @override
  Future<void> refreshAll() async {}
}

CatalogItem _item(int id, {bool added = false}) => CatalogItem(
      id: id,
      name: 'পণ্য $id খুব লম্বা নামের একটি পণ্য যা দুই লাইনে যাবে',
      suggestedPrice: 75.5,
      alreadyAdded: added,
      unit: 'kg',
    );

void main() {
  late ReadyCatalogController controller;

  setUp(() {
    controller = Get.put<ReadyCatalogController>(_FakeController());
    controller.items.assignAll([_item(1), _item(2), _item(3, added: true)]);
    controller.categories
        .assignAll(const [CatalogCategory(id: 1, name: 'Rice', total: 3)]);
  });
  tearDown(Get.reset);

  Future<void> show(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(home: ReadyCatalogView()));
    await tester.pump();
  }

  test('reads Bangla digits and refuses empty or zero prices', () {
    final selection = CatalogSelection(_item(1));
    expect(selection.price, '75.50');
    selection.price = '১২০.৫';
    selection.stock = '২৫';
    expect(selection.priceValue, 120.5);
    expect(selection.stockValue, 25);
    selection.price = '0';
    expect(selection.priceValue, isNull);
    selection.price = '';
    expect(selection.priceValue, isNull);
  });

  test('reads an API item', () {
    final item = CatalogItem.fromJson({
      'catalog_product_id': 7,
      'name': 'Milk',
      'suggested_price': 95,
      'already_added_to_store': true,
    });
    expect([item.id, item.suggestedPrice, item.alreadyAdded], [7, 95.0, true]);
  });

  test('does not submit without a price or above the package limit', () async {
    controller.toggle(_item(1));
    controller.selected[1]!.price = '';
    expect(await controller.submit(), isNull);
    expect(controller.submitError.value, contains('সঠিক দাম'));

    controller.selected[1]!.price = '50';
    controller.remainingLimit.value = 0;
    expect(await controller.submit(), isNull);
    expect(controller.submitError.value, contains('প্যাকেজে'));
  });

  testWidgets('add product sheet opens the ready catalog', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
      home: const Scaffold(
          body:
              TextButton(onPressed: showAddProductOptions, child: Text('add'))),
      getPages: [
        GetPage(
            name: Routes.READY_CATALOG, page: () => const ReadyCatalogView())
      ],
    ));
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('রেডি ক্যাটালগ থেকে নিন'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadyCatalogView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('picks items and opens the price step at ${size.width}',
        (tester) async {
      controller.remainingLimit.value = 5;
      await show(tester, size);

      await tester.tap(find.textContaining('পণ্য 1'));
      await tester.tap(find.textContaining('পণ্য 2'));
      await tester.pump();
      expect(controller.selected.length, 2);

      controller.toggle(controller.items[2]);
      expect(controller.selected.length, 2,
          reason: 'already added items cannot be picked');

      await tester.tap(find.text('দাম ঠিক করুন'));
      await tester.pumpAndSettle();
      expect(find.byType(ReadyCatalogReviewView), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '80');
      expect(controller.selected[1]!.priceValue, 80);

      await tester.tap(find.byTooltip('বাদ দিন').first);
      await tester.pump();
      expect(controller.selected.keys, [2]);
      expect(find.widgetWithText(TextFormField, '75.50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
