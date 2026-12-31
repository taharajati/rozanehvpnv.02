// Pictures of the home page in its states, for a look without a phone:
//
//     flutter test --update-goldens tool/look_test.dart
//
// writes them to build/look.
import 'dart:convert';

import 'package:arman_vpn/app_settings.dart';
import 'package:arman_vpn/core/core_controller.dart';
import 'package:arman_vpn/ui/app.dart';
import 'package:arman_vpn/ui/rozaneh_guide.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/widget_test.dart' show FakeApi, stillMotion;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final font in fonts.cast<Map<String, Object?>>()) {
      final loader = FontLoader(font['family']! as String);
      for (final file in (font['fonts']! as List).cast<Map>()) {
        loader.addFont(rootBundle.load(file['asset']! as String));
      }
      await loader.load();
    }
  });

  Future<void> picture(
    WidgetTester tester,
    String name,
    FakeApi api, {
    ThemeMode theme = ThemeMode.dark,
    bool firstRun = false,
    bool connected = false,
    Size size = const Size(400, 860),
    Widget? page,
  }) async {
    stillMotion(tester);
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final core = CoreController(
      () async => api,
      pollInterval: const Duration(hours: 1),
    );
    final settings = AppSettings()
      ..language = 'fa'
      ..themeMode = theme
      ..firstRun = firstRun;
    await tester.pumpWidget(VpnApp(core: core, settings: settings));
    core.start();
    await tester.pumpAndSettle();
    if (connected) await core.runTest();
    if (page != null) {
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push<void>(MaterialPageRoute(builder: (_) => page))
          .ignore();
    }
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/logo.png'),
        tester.element(find.byType(Scaffold).first),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(VpnApp),
      matchesGoldenFile('../build/look/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    core.dispose();
  }

  FakeApi phone() => FakeApi()..systemProxySupported = false;

  testWidgets('welcome', (t) => picture(t, 'welcome', phone(), firstRun: true));
  testWidgets(
    'start',
    (t) => picture(
      t,
      'start',
      phone()
        ..hasAccounts = false
        ..on = false,
    ),
  );
  testWidgets(
    'guide',
    (t) => picture(
      t,
      'guide',
      phone(),
      size: const Size(400, 1260),
      page: const RozanehGuidePage(),
    ),
  );
  testWidgets(
    'signin',
    (t) => picture(
      t,
      'signin',
      phone(),
      page: Scaffold(
        appBar: AppBar(title: const Text('ساخت اکانت یا ورود')),
        body: ListView(
          children: [
            for (final step in SignInPageStep.values) ...[
              SignInGuideBar(step: step),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    ),
  );
  testWidgets('off', (t) => picture(t, 'off', phone()..on = false));
  testWidgets(
    'connecting',
    (t) => picture(t, 'connecting', phone()..connectPending = true),
  );
  testWidgets(
    'connected',
    (t) => picture(t, 'connected', phone(), connected: true),
  );
  testWidgets(
    'day',
    (t) => picture(
      t,
      'day',
      phone(),
      connected: true,
      theme: ThemeMode.light,
    ),
  );
  testWidgets(
    'desktop',
    (t) => picture(
      t,
      'desktop',
      FakeApi(),
      connected: true,
      size: const Size(1100, 860),
    ),
  );
}
