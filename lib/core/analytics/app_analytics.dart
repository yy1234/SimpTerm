import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_analytics_sender_stub.dart'
    if (dart.library.io) 'app_analytics_sender_io.dart'
    as analytics_sender;

/// 统一的埋点事件枚举，避免业务层散落字符串字面量。
enum AnalyticsEventType {
  sshConnectSuccess('ssh_connect_success'),
  m1Activation('m1_activation');

  final String value;
  const AnalyticsEventType(this.value);
}

class AnalyticsEvent {
  final String name;
  final DateTime occurredAt;
  final Map<String, Object?> properties;

  const AnalyticsEvent({
    required this.name,
    required this.occurredAt,
    this.properties = const {},
  });
}

abstract class AppAnalytics {
  Future<void> track(String name, {Map<String, Object?> properties = const {}});

  Future<void> trackEvent(
    AnalyticsEventType type, {
    Map<String, Object?> properties = const {},
  }) {
    return track(type.value, properties: properties);
  }
}

class InMemoryAppAnalytics extends AppAnalytics {
  final List<AnalyticsEvent> _events = [];

  List<AnalyticsEvent> get events => List.unmodifiable(_events);

  @override
  Future<void> track(
    String name, {
    Map<String, Object?> properties = const {},
  }) async {
    _events.add(
      AnalyticsEvent(
        name: name,
        occurredAt: DateTime.now().toUtc(),
        properties: Map<String, Object?>.from(properties),
      ),
    );
  }
}

typedef AnalyticsHttpSender =
    Future<void> Function({
      required Uri uri,
      required Map<String, String> headers,
      required String body,
    });

class HttpAppAnalytics extends AppAnalytics {
  final Uri endpoint;
  final String? apiKey;
  final DateTime Function() _now;
  final AnalyticsHttpSender _sender;

  HttpAppAnalytics({
    required this.endpoint,
    this.apiKey,
    DateTime Function()? now,
    AnalyticsHttpSender? sender,
  }) : _now = now ?? DateTime.now,
       _sender = sender ?? analytics_sender.sendAnalyticsRequest;

  @override
  Future<void> track(
    String name, {
    Map<String, Object?> properties = const {},
  }) async {
    final occurredAt = _now().toUtc();

    final headers = <String, String>{'content-type': 'application/json'};
    if (apiKey != null && apiKey!.trim().isNotEmpty) {
      headers['authorization'] = 'Bearer ${apiKey!.trim()}';
    }

    final payload = jsonEncode({
      'event': name,
      'occurred_at': occurredAt.toIso8601String(),
      'properties': Map<String, Object?>.from(properties),
    });

    try {
      await _sender(uri: endpoint, headers: headers, body: payload);
    } catch (_) {
      // Analytics failures should never block core product flows.
    }
  }
}

class CompositeAppAnalytics extends AppAnalytics {
  final List<AppAnalytics> delegates;

  CompositeAppAnalytics(this.delegates);

  @override
  Future<void> track(
    String name, {
    Map<String, Object?> properties = const {},
  }) async {
    for (final analytics in delegates) {
      await analytics.track(name, properties: properties);
    }
  }
}

const _defaultEndpoint = String.fromEnvironment('SIMPTERM_ANALYTICS_ENDPOINT');
const _defaultApiKey = String.fromEnvironment('SIMPTERM_ANALYTICS_API_KEY');

AppAnalytics createDefaultAnalytics({
  String endpoint = _defaultEndpoint,
  String apiKey = _defaultApiKey,
}) {
  final memory = InMemoryAppAnalytics();
  final rawEndpoint = endpoint.trim();

  if (rawEndpoint.isEmpty) {
    return memory;
  }

  final uri = Uri.tryParse(rawEndpoint);
  if (uri == null || !uri.hasScheme) {
    return memory;
  }

  return CompositeAppAnalytics([
    memory,
    HttpAppAnalytics(
      endpoint: uri,
      apiKey: apiKey.trim().isEmpty ? null : apiKey,
    ),
  ]);
}

final appAnalyticsProvider = Provider<AppAnalytics>((ref) {
  return createDefaultAnalytics();
});
