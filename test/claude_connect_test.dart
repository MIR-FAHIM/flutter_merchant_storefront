import 'package:ecom_delivery_flutter/app/api_providers/api_url.dart';
import 'package:ecom_delivery_flutter/app/modules/claude_connect/views/claude_connect_view.dart';
import 'package:ecom_delivery_flutter/app/modules/home/controllers/home_controller.dart';
import 'package:ecom_delivery_flutter/app/modules/home/views/home_view.dart';
import 'package:ecom_delivery_flutter/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _FakeHomeController extends HomeController {
  @override
  // ignore: must_call_super
  Future<void> onInit() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('BanglaFont')
          ..addFont(rootBundle.load('assets/font/Kalpurush.ttf')))
        .load();
  });
  tearDown(Get.reset);

  void screen(WidgetTester tester, Size size, double textScale) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  const screens = [
    (Size(320, 568), 1.0),
    (Size(360, 780), 1.3),
    (Size(412, 915), 1.0),
    (Size(800, 1200), 1.0),
  ];

  for (final (size, scale) in screens) {
    testWidgets('home bar fits and opens Claude at ${size.width} x$scale',
        (tester) async {
      screen(tester, size, scale);
      final home = _FakeHomeController();
      home.unreadChatCount.value = 120;
      Get.put<HomeController>(home);

      await tester.pumpWidget(GetMaterialApp(
        theme: ThemeData(fontFamily: 'BanglaFont'),
        home: const HomeView(),
        getPages: [
          GetPage(
            name: Routes.CLAUDE_CONNECT,
            page: () => const ClaudeConnectView(),
          ),
        ],
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);

      for (final tip in ['Claude', 'কাস্টমার', 'নোটিফিকেশন']) {
        final box = tester.getRect(find.byTooltip(tip));
        expect(box.left >= 0 && box.right <= size.width, isTrue, reason: tip);
      }
      final calculator = size.width >= 412
          ? find.text('ক্যালকুলেটর')
          : find.byTooltip('ক্যালকুলেটর');
      expect(calculator, findsOneWidget);
      expect(
        tester.getRect(calculator).right,
        lessThanOrEqualTo(tester.getRect(find.byTooltip('Claude')).left),
      );

      await tester.tap(find.byTooltip('Claude'));
      // The home screen has an endless loading animation, so do not settle.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ClaudeConnectView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('the Claude logo is part of the app', () async {
    final data = await rootBundle.load(ClaudeIcon.asset);
    expect(data.lengthInBytes, greaterThan(0));
  });

  testWidgets('copies the address and opens the right Claude pages',
      (tester) async {
    screen(tester, const Size(320, 568), 1.5);
    final opened = <String>[];
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(launcher, (call) async {
      opened.add('${(call.arguments as Map)['url']}');
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      messenger.setMockMethodCallHandler(launcher, null);
    });

    await tester.pumpWidget(GetMaterialApp(
      theme: ThemeData(fontFamily: 'BanglaFont'),
      home: const ClaudeConnectView(),
    ));
    expect(
      ApiClient.claudeConnector,
      'https://myzooapi.myzoo.asia/public/api/mcp',
    );

    final connect = find.text('ঠিকানা কপি করে Claude খুলুন');
    await tester.scrollUntilVisible(connect, 150);
    await tester.ensureVisible(connect);
    await tester.pumpAndSettle();
    await tester.tap(connect);
    await tester.pumpAndSettle();
    expect(copied, ApiClient.claudeConnector);
    expect(opened, contains('https://claude.ai/customize/connectors'));

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final chat = find.text('Claude-এ যান');
    await tester.scrollUntilVisible(chat, 150);
    await tester.ensureVisible(chat);
    await tester.pumpAndSettle();
    await tester.tap(chat);
    await tester.pumpAndSettle();
    expect(opened, contains('https://claude.ai/new'));
    expect(tester.takeException(), isNull);
  });
}
