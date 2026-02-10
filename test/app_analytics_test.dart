import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/analytics/app_analytics.dart';

void main() {
  test('http analytics sends event payload with auth header', () async {
    Uri? capturedUri;
    Map<String, String>? capturedHeaders;
    String? capturedBody;

    final analytics = HttpAppAnalytics(
      endpoint: Uri.parse('https://example.com/track'),
      apiKey: 'token-123',
      now: () => DateTime.utc(2026, 2, 6, 12),
      sender: ({required uri, required headers, required body}) async {
        capturedUri = uri;
        capturedHeaders = headers;
        capturedBody = body;
      },
    );

    await analytics.trackEvent(
      AnalyticsEventType.m1Activation,
      properties: {'source': 'quick_connect'},
    );

    expect(capturedUri, Uri.parse('https://example.com/track'));
    expect(capturedHeaders?['authorization'], 'Bearer token-123');

    final payload = jsonDecode(capturedBody!) as Map<String, dynamic>;
    expect(payload['event'], AnalyticsEventType.m1Activation.value);
    expect(payload['occurred_at'], '2026-02-06T12:00:00.000Z');
    expect(
      (payload['properties'] as Map<String, dynamic>)['source'],
      'quick_connect',
    );
  });

  test('http analytics does not throw when sender fails', () async {
    final analytics = HttpAppAnalytics(
      endpoint: Uri.parse('https://example.com/track'),
      sender: ({required uri, required headers, required body}) async {
        throw Exception('network down');
      },
    );

    await analytics.trackEvent(AnalyticsEventType.sshConnectSuccess);
  });

  test('default analytics falls back to in-memory without endpoint', () {
    final analytics = createDefaultAnalytics(endpoint: '');
    expect(analytics, isA<InMemoryAppAnalytics>());
  });
}
