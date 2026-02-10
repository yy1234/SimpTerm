import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simptem/core/analytics/app_analytics.dart';
import 'package:simptem/core/di/settings_providers.dart';

const _installAtMsKey = 'metrics.install_at_ms';
const _firstConnectAtMsKey = 'metrics.first_connect_success_at_ms';
const _m1WindowMs = 24 * 60 * 60 * 1000;

enum ConnectSource {
  quickConnect('quick_connect'),
  savedHost('saved_host');

  final String value;
  const ConnectSource(this.value);
}

enum ConnectAuthType {
  password('password'),
  key('key');

  final String value;
  const ConnectAuthType(this.value);

  static ConnectAuthType fromRaw(String raw) {
    return raw.trim().toLowerCase() == ConnectAuthType.key.value
        ? ConnectAuthType.key
        : ConnectAuthType.password;
  }
}

class ActivationMetrics {
  final AppAnalytics _analytics;
  final SharedPreferences? _prefs;
  final DateTime Function() _now;

  int? _memoryInstallAtMs;
  int? _memoryFirstConnectAtMs;

  ActivationMetrics({
    required AppAnalytics analytics,
    SharedPreferences? prefs,
    DateTime Function()? now,
  }) : _analytics = analytics,
       _prefs = prefs,
       _now = now ?? DateTime.now;

  Future<void> recordConnectSuccess({
    required ConnectSource source,
    required ConnectAuthType authType,
  }) async {
    // 统一使用 UTC 时间戳，减少跨时区统计偏差。
    final now = _now().toUtc().millisecondsSinceEpoch;
    // installAt 首次懒初始化：首次成功连接时补写安装时间。
    final installAt = await _readInt(_installAtMsKey) ?? now;
    if (await _readInt(_installAtMsKey) == null) {
      await _writeInt(_installAtMsKey, installAt);
    }

    final firstConnectAt = await _readInt(_firstConnectAtMsKey);
    final isFirstSuccess = firstConnectAt == null;
    final firstSuccessAt = isFirstSuccess ? now : firstConnectAt;

    if (isFirstSuccess) {
      await _writeInt(_firstConnectAtMsKey, now);
    }

    final firstWithin24h = (firstSuccessAt - installAt) <= _m1WindowMs;

    await _analytics.trackEvent(
      AnalyticsEventType.sshConnectSuccess,
      properties: {
        'source': source.value,
        'auth_type': authType.value,
        'is_first_success': isFirstSuccess,
        'first_success_within_24h': firstWithin24h,
      },
    );

    if (isFirstSuccess && firstWithin24h) {
      await _analytics.trackEvent(
        AnalyticsEventType.m1Activation,
        properties: {'source': source.value, 'auth_type': authType.value},
      );
    }
  }

  Future<int?> _readInt(String key) async {
    if (_prefs != null) return _prefs.getInt(key);
    if (key == _installAtMsKey) return _memoryInstallAtMs;
    return _memoryFirstConnectAtMs;
  }

  Future<void> _writeInt(String key, int value) async {
    if (_prefs != null) {
      await _prefs.setInt(key, value);
      return;
    }
    if (key == _installAtMsKey) {
      _memoryInstallAtMs = value;
    } else {
      _memoryFirstConnectAtMs = value;
    }
  }
}

final activationMetricsProvider = Provider<ActivationMetrics>((ref) {
  final analytics = ref.read(appAnalyticsProvider);
  final isWidgetTest = const bool.fromEnvironment('FLUTTER_TEST');

  if (isWidgetTest) {
    // 测试环境走内存实现，避免 SharedPreferences 初始化依赖。
    return ActivationMetrics(analytics: analytics);
  }

  SharedPreferences? prefs;
  try {
    prefs = ref.read(sharedPreferencesProvider);
  } catch (_) {
    prefs = null;
  }

  return ActivationMetrics(analytics: analytics, prefs: prefs);
});
