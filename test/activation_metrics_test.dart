import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/analytics/activation_metrics.dart';
import 'package:simptem/core/analytics/app_analytics.dart';

void main() {
  test('first success within 24h emits m1 activation event', () async {
    final analytics = InMemoryAppAnalytics();
    final metrics = ActivationMetrics(
      analytics: analytics,
      now: () => DateTime.utc(2026, 2, 6, 12),
    );

    await metrics.recordConnectSuccess(
      source: ConnectSource.quickConnect,
      authType: ConnectAuthType.password,
    );

    final names = analytics.events.map((e) => e.name).toList();
    expect(names, contains(AnalyticsEventType.sshConnectSuccess.value));
    expect(names, contains(AnalyticsEventType.m1Activation.value));

    final first = analytics.events.firstWhere(
      (e) => e.name == AnalyticsEventType.sshConnectSuccess.value,
    );
    expect(first.properties['is_first_success'], true);
    expect(first.properties['first_success_within_24h'], true);
  });

  test('second success does not emit m1 activation again', () async {
    final analytics = InMemoryAppAnalytics();
    var now = DateTime.utc(2026, 2, 6, 12);
    final metrics = ActivationMetrics(analytics: analytics, now: () => now);

    await metrics.recordConnectSuccess(
      source: ConnectSource.quickConnect,
      authType: ConnectAuthType.password,
    );
    now = DateTime.utc(2026, 2, 7, 12, 1);
    await metrics.recordConnectSuccess(
      source: ConnectSource.savedHost,
      authType: ConnectAuthType.password,
    );

    final activationCount = analytics.events
        .where((e) => e.name == AnalyticsEventType.m1Activation.value)
        .length;
    expect(activationCount, 1);

    final second = analytics.events
        .where((e) => e.name == AnalyticsEventType.sshConnectSuccess.value)
        .last;
    expect(second.properties['is_first_success'], false);
  });
}
