import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ecom_delivery_flutter/app/models/order/order_list_model.dart';
import 'package:ecom_delivery_flutter/app/modules/order/view/widgets/order_card.dart';
import 'package:ecom_delivery_flutter/app/modules/order/view/widgets/order_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, String> _strings(String locale) {
  final translations = <String, String>{};
  void flatten(Map values, [String prefix = '']) {
    for (final entry in values.entries) {
      final key = prefix.isEmpty ? '${entry.key}' : '$prefix.${entry.key}';
      if (entry.value is Map) {
        flatten(entry.value as Map, key);
      } else {
        translations[key] = '${entry.value}';
      }
    }
  }

  flatten(jsonDecode(File('assets/locales/$locale.json').readAsStringSync())
      as Map);
  return translations;
}

OrderInfo _order({String status = 'Pending', bool bangla = false}) => OrderInfo(
      id: 123,
      orderNumber: 'ORD-20261006-0123',
      status: status,
      customerName: bangla ? 'মোহাম্মদ আরিফ হোসেন' : 'Mohammad Arif Hossain',
      customerPhone: '01700000000',
      shippingAddress: bangla ? 'ধানমন্ডি, ঢাকা' : 'Dhanmondi, Dhaka',
      paymentMethod: 'baki',
      paymentStatus: 'partially_paid',
      total: 1250,
      paidAmount: 750,
      dueAmount: 500,
      createdAt: DateTime(2026, 10, 6, 14, 30),
      items: [
        ShopOrderItem(productName: bangla ? 'চাল ৫ কেজি' : 'Rice 5kg', qty: 1),
        ShopOrderItem(
            productName: bangla ? 'সয়াবিন তেল ১ লিটার' : 'Soybean oil 1L',
            qty: 2),
        ShopOrderItem(productName: bangla ? 'লবণ' : 'Salt', qty: 1),
      ],
    );

Future<void> _pumpCard(WidgetTester tester, Widget card,
    {double width = 390, double textScale = 1, bool bangla = false}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  Get.locale = bangla ? const Locale('bn', 'BD') : const Locale('en', 'US');
  await tester.pumpWidget(GetMaterialApp(
    locale: bangla ? const Locale('bn', 'BD') : const Locale('en', 'US'),
    translationsKeys: {
      'en_US': _strings('en_US'),
      'bn_BD': _strings('bn_BD'),
    },
    theme: ThemeData(fontFamily: 'BanglaFont'),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      backgroundColor: const Color(0xFF111213),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: card,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('BanglaFont')
          ..addFont(rootBundle.load('assets/font/Kalpurush.ttf')))
        .load();
    await (FontLoader('MaterialIcons')
          ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
        .load();
  });
  tearDown(() {
    Get.reset();
    Get.clearTranslations();
  });

  test('status colors distinguish progress, success, and problem orders', () {
    final pending = OrderStatusBadge.styleFor('Pending', isLight: true);
    final confirmed = OrderStatusBadge.styleFor('Confirmed', isLight: true);
    final completed = OrderStatusBadge.styleFor('Completed', isLight: true);
    final cancelled = OrderStatusBadge.styleFor('Cancelled', isLight: true);
    expect(pending.color, const Color(0xFF995B00));
    expect(confirmed.color, const Color(0xFF2456AD));
    expect(completed.color, const Color(0xFF167044));
    expect(cancelled.color, const Color(0xFFB32936));
    expect(OrderStatusBadge.styleFor('out_for_delivery', isLight: true).color,
        const Color(0xFF067589));
    expect(OrderStatusBadge.styleFor('canceled', isLight: true).color,
        cancelled.color);
    expect(OrderStatusBadge.styleFor('Pending').color, const Color(0xFFF59E0B));
    expect(pending.backgroundColor.computeLuminance(), greaterThan(0.8));
  });

  testWidgets(
      'shows a light card with customer, total, due, and product summary',
      (tester) async {
    await _pumpCard(tester, OrderCard(order: _order(), onTap: () {}));
    final material = tester
        .widget<Material>(find.byKey(const ValueKey('seller-order-card')));
    expect(material.color, Colors.white);
    expect(find.text('Mohammad Arif Hossain'), findsOneWidget);
    expect(find.text('৳1,250'), findsOneWidget);
    expect(find.text('Amount due: ৳500'), findsOneWidget);
    expect(find.text('Paid: ৳750'), findsOneWidget);
    expect(find.text('3 products · 4 units'), findsOneWidget);
    expect(find.text('+1 more products'), findsOneWidget);
    expect(find.byTooltip('Call customer'), findsOneWidget);
    expect(find.byTooltip('Message customer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AamarPay is online and missing payment data is not treated as paid',
      (tester) async {
    await _pumpCard(
        tester,
        OrderCard(
          order: OrderInfo(
              id: 8,
              status: 'Completed',
              total: 100,
              paymentMethod: 'aamarpay'),
          onTap: () {},
        ));
    expect(find.text('Online Payment / AamarPay'), findsOneWidget);
    expect(find.text('Payment not recorded'), findsOneWidget);
    expect(find.text('Paid'), findsNothing);
    expect(find.byKey(const ValueKey('seller-order-due')), findsNothing);
    final call = tester.widget<IconButton>(
        find.widgetWithIcon(IconButton, Icons.phone_outlined));
    expect(call.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'legacy item cards and blank customer fields keep their fallbacks',
      (tester) async {
    await _pumpCard(
        tester,
        OrderCard(
          item: ShopOrderItem(
            orderId: 11,
            productName: 'Rice',
            qty: 2,
            lineTotal: 250,
            order: OrderInfo(
                id: 11,
                customerName: ' ',
                customerPhone: '',
                user:
                    OrderUser(name: 'Fallback customer', phone: '01711111111')),
          ),
          onTap: () {},
        ));
    expect(find.text('ORD-11'), findsOneWidget);
    expect(find.text('Fallback customer'), findsOneWidget);
    expect(find.text('01711111111'), findsOneWidget);
    expect(find.text('Rice  ×2'), findsOneWidget);
    expect(find.text('৳250'), findsOneWidget);
    expect(
        tester
            .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.phone_outlined))
            .onPressed,
        isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('card and detail button preserve the open-order action',
      (tester) async {
    var opens = 0;
    await _pumpCard(tester, OrderCard(order: _order(), onTap: () => opens++));
    await tester.tap(find.text('Mohammad Arif Hossain'));
    expect(opens, 1);
    await tester.ensureVisible(find.text('View details'));
    await tester.tap(find.text('View details'));
    expect(opens, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('copy button copies the number without opening the order',
      (tester) async {
    String? copied;
    var opens = 0;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await _pumpCard(tester, OrderCard(order: _order(), onTap: () => opens++));
    await tester.tap(find.byTooltip('Copy order number'));
    await tester.pumpAndSettle();
    expect(copied, 'ORD-20261006-0123');
    expect(opens, 0);
    expect(find.text('Order number copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing app language updates the visible card', (tester) async {
    await _pumpCard(tester, OrderCard(order: _order(), onTap: () {}));
    expect(find.text('Pending'), findsOneWidget);
    await Get.updateLocale(const Locale('bn', 'BD'));
    await tester.pumpAndSettle();
    expect(find.text('অপেক্ষমাণ'), findsOneWidget);
    expect(find.text('অর্ডারের মোট টাকা'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    for (final scale in [1.0, 1.8]) {
      testWidgets('fits width $width and text scale $scale in both languages',
          (tester) async {
        for (final bangla in [false, true]) {
          final sample = _order(bangla: bangla).copyWith(
            orderNumber: 'ORD-20261006-0123456789012345678901234567890',
          );
          await _pumpCard(tester, OrderCard(order: sample, onTap: () {}),
              width: width, textScale: scale, bangla: bangla);
          expect(
              find.text(
                  bangla ? 'মোহাম্মদ আরিফ হোসেন' : 'Mohammad Arif Hossain'),
              findsOneWidget);
          expect(find.text(bangla ? 'অপেক্ষমাণ' : 'Pending'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  if (const bool.fromEnvironment('ORDER_CARD_PREVIEW')) {
    for (final bangla in [false, true]) {
      testWidgets('render order card preview ${bangla ? 'bn' : 'en'}',
          (tester) async {
        tester.view.physicalSize = const Size(390, 1500);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final boundaryKey = GlobalKey();
        await tester.pumpWidget(GetMaterialApp(
          locale: bangla ? const Locale('bn', 'BD') : const Locale('en', 'US'),
          translationsKeys: {
            'en_US': _strings('en_US'),
            'bn_BD': _strings('bn_BD')
          },
          theme: ThemeData(fontFamily: 'BanglaFont'),
          home: RepaintBoundary(
            key: boundaryKey,
            child: Scaffold(
              backgroundColor: const Color(0xFF111213),
              appBar: AppBar(
                backgroundColor: const Color(0xFF111213),
                title: Text(bangla ? 'অর্ডার' : 'Orders',
                    style: const TextStyle(color: Colors.white)),
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  OrderCard(order: _order(bangla: bangla), onTap: () {}),
                  const SizedBox(height: 12),
                  OrderCard(
                      order: OrderInfo(
                        id: 124,
                        orderNumber: 'POS-20261006-0124',
                        status: 'Completed',
                        customerName: bangla ? 'সাবিনা আক্তার' : 'Sabina Akter',
                        paymentMethod: 'cash',
                        paymentStatus: 'paid',
                        total: 840,
                        items: [
                          ShopOrderItem(
                              productName: bangla ? 'দুধ ১ লিটার' : 'Milk 1L',
                              qty: 3)
                        ],
                      ),
                      onTap: () {}),
                  const SizedBox(height: 12),
                  OrderCard(
                      order: OrderInfo(
                          id: 125,
                          status: 'Cancelled',
                          total: 340,
                          customerName: bangla ? 'রহিম উদ্দিন' : 'Rahim Uddin',
                          paymentMethod: 'aamarpay',
                          paymentStatus: 'refunded'),
                      onTap: () {}),
                ]),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final boundary = boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file =
              File('.dart_tool/order-card-${bangla ? 'bn' : 'en'}.png');
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      });
    }
  }
}
