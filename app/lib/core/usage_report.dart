import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../app_info.dart';
import '../app_settings.dart';
import 'core_controller.dart';
import 'models.dart';
import 'models_more.dart';
import 'updates.dart';

/// Where the anonymous daily report goes; empty (a build that names none)
/// turns the whole feature off, its switch included.
const statsUrl = String.fromEnvironment('STATS_URL');

/// The anonymous daily report, only while the user's switch is on: a random
/// number for this copy of the app, its version and system, whether it
/// connected (else the kind of failure), and the megabytes of each day.
/// Never an account, an email, an address, or a site.
///
/// Once a day, and once more if the first said that it did not connect and
/// then it did. While connected it goes through the VPN itself.
class UsageReport {
  UsageReport(this._core, this._settings, {this.send = _post});

  static UsageReport? _running;

  static void start(CoreController core, AppSettings settings) {
    if (statsUrl.isEmpty || _running != null) return;
    _running = UsageReport(core, settings).._begin();
  }

  final CoreController _core;
  final AppSettings _settings;

  /// Sends the body through a proxy ("host:port", or directly for null);
  /// throws when it did not arrive.
  final Future<void> Function(String body, String? proxy) send;

  /// A failure is reported only this long after the start: before, it may
  /// still be on its way.
  static const patience = Duration(minutes: 2);
  static const _retryAfter = Duration(minutes: 15);

  final DateTime _started = DateTime.now();
  DateTime? _tried;
  bool _busy = false;

  void _begin() {
    _core.addListener(() => unawaited(look()));
    Timer.periodic(const Duration(minutes: 5), (_) => unawaited(look()));
  }

  static String dayOf(DateTime t) => t.toIso8601String().substring(0, 10);

  /// Sends the report when one is due.
  Future<void> look({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final status = _core.status;
    final api = _core.api;
    if (_busy ||
        _settings.shareStats != true ||
        _settings.statsId.isEmpty ||
        status == null ||
        api == null) {
      return;
    }
    final ok = status.confirmedBy(_core.lastTest);
    final today = dayOf(at);
    if (_settings.statsSentDay == today && (_settings.statsSentOk || !ok)) {
      return;
    }
    if (!ok && at.difference(_started) < patience) return;
    final tried = _tried;
    if (tried != null && at.difference(tried) < _retryAfter) return;
    _busy = true;
    _tried = at;
    try {
      final body = jsonEncode(
        report(
          id: _settings.statsId,
          system: Platform.operatingSystem,
          ok: ok,
          error: ok ? '' : status.connectFailure,
          usage: await api.usage(),
          since: _settings.statsSentDay,
          today: today,
        ),
      );
      // Turned off meanwhile: nothing goes.
      if (_settings.shareStats != true) return;
      await send(body, ok ? updateProxy(status) : null);
      _tried = null;
      if (_settings.shareStats == true) {
        _settings.update(statsSentDay: today, statsSentOk: ok);
      }
    } on Exception {
      // No network, or no answer: later.
    } finally {
      _busy = false;
    }
  }

  /// All that is sent. The days are those from the last report on, its own
  /// again too, since that day was not over yet.
  @visibleForTesting
  static Map<String, Object?> report({
    required String id,
    required String system,
    required bool ok,
    required String error,
    required DataUsage usage,
    required String since,
    required String today,
    String version = appVersion,
  }) {
    final days = <String, int>{};
    for (final d in usage.days) {
      final date = d.date;
      if (date == null || days.length >= 31) continue;
      final day = dayOf(date);
      if (day.compareTo(today) > 0) continue;
      if (day.compareTo(since.isEmpty ? today : since) < 0) continue;
      days[day] = d.counts.vpn.total ~/ (1024 * 1024);
    }
    return {
      'id': id,
      'version': version,
      'os': system,
      'ok': ok,
      'error': error,
      'days': days,
    };
  }

  static Future<void> _post(String body, String? proxy) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..findProxy = (_) => proxy == null ? 'DIRECT' : 'PROXY $proxy';
    try {
      final req = await client
          .postUrl(Uri.parse(statsUrl))
          .timeout(const Duration(seconds: 20));
      req.headers
        ..contentType = ContentType.json
        ..set(HttpHeaders.userAgentHeader, 'rozaneh-vpn');
      final bytes = utf8.encode(body);
      req
        ..contentLength = bytes.length
        ..add(bytes);
      final res = await req.close().timeout(const Duration(seconds: 20));
      await res.drain<void>().timeout(const Duration(seconds: 20));
      if (res.statusCode != 204) throw HttpException('${res.statusCode}');
    } finally {
      client.close(force: true);
    }
  }
}
