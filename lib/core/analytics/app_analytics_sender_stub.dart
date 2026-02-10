Future<void> sendAnalyticsRequest({
  required Uri uri,
  required Map<String, String> headers,
  required String body,
}) async {
  throw UnsupportedError('HTTP analytics is not supported on this platform.');
}
