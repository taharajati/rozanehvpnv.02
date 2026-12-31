import 'dart:convert';
import 'dart:io';

import 'package:arman_vpn/app_settings.dart';
import 'package:arman_vpn/core/core_controller.dart';
import 'package:arman_vpn/core/models_more.dart';
import 'package:arman_vpn/core/usage_report.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show FakeApi;

void main() {
  const mb = 1024 * 1024;
  DataUsage usage(Map<String, int> days) => DataUsage.fromJson({
    'days': [
      for (final d in days.entries)
        {
          'date': d.key,
          'vpn': {'up': 0, 'down': d.value * mb},
          'direct': {'up': 0, 'down': 99 * mb},
        },
    ],
  });

  test('the report holds these fields and no others', () {
    final report = UsageReport.report(
      id: 'a' * 32,
      system: 'android',
      ok: true,
      error: '',
      usage: usage({'2026-12-31': 5, '2026-12-30': 700, '2026-12-28': 9}),
      since: '2026-12-30',
      today: '2026-12-31',
      version: '1.0.26',
    );
    expect(report, {
      'id': 'a' * 32,
      'version': '1.0.26',
      'os': 'android',
      'ok': true,
      'error': '',
      'days': {'2026-12-31': 5, '2026-12-30': 700},
    });
  });

  test('the first report has only its own day', () {
    final report = UsageReport.report(
      id: 'a' * 32,
      system: 'android',
      ok: false,
      error: 'unreachable',
      usage: usage({'2026-12-31': 5, '2026-12-30': 700}),
      since: '',
      today: '2026-12-31',
    );
    expect(report['days'], {'2026-12-31': 5});
  });

  test('the random number goes when the switch does, and comes back new', () {
    final settings = AppSettings();
    expect(settings.shareStats, isNull);
    expect(settings.statsId, isEmpty);
    settings.update(shareStats: true);
    final first = settings.statsId;
    expect(first, matches(RegExp(r'^[0-9a-f]{32}$')));
    settings.update(shareStats: true, statsSentDay: '2026-12-31');
    expect(settings.statsId, first);
    settings.update(shareStats: false);
    expect(settings.statsId, isEmpty);
    expect(settings.statsSentDay, isEmpty);
    settings.update(shareStats: true);
    expect(settings.statsId, isNot(first));
  });

  test('the choice outlasts a restart', () async {
    final dir = Directory.systemTemp.createTempSync('usage_report_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final settings = AppSettings(file: File('${dir.path}/app-settings.json'));
    settings.update(shareStats: true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final loaded = await AppSettings.load(dir.path);
    expect(loaded.shareStats, isTrue);
    expect(loaded.statsId, settings.statsId);
  });

  testWidgets('nothing is sent until the switch is on, then once a day', (
    tester,
  ) async {
    final api = FakeApi();
    final core = CoreController(
      () async => api,
      pollInterval: const Duration(hours: 1),
    )..start();
    await tester.pump();
    await tester.pump();
    final settings = AppSettings();
    final sent = <Map<String, Object?>>[];
    final report = UsageReport(
      core,
      settings,
      send: (body, _) async =>
          sent.add(jsonDecode(body) as Map<String, Object?>),
    );
    final later = DateTime.now().add(const Duration(minutes: 5));

    await report.look(now: later);
    settings.update(shareStats: false);
    await report.look(now: later);
    expect(sent, isEmpty);

    settings.update(shareStats: true);
    await report.look(now: later);
    expect(sent.single['id'], settings.statsId);
    final ok = sent.single['ok'];
    await report.look(now: later);
    expect(sent, hasLength(1));

    settings.update(statsSentDay: '2020-01-01');
    await report.look(now: later.add(const Duration(hours: 1)));
    expect(sent, hasLength(2));
    expect(sent.last['ok'], ok);
    core.dispose();
  });
}
