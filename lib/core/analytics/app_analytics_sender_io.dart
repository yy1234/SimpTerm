import 'dart:io';

Future<void> sendAnalyticsRequest({
  required Uri uri,
  required Map<String, String> headers,
  required String body,
}) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(uri);
    headers.forEach(request.headers.set);
    request.write(body);
    final response = await request.close();
    await response.drain();
  } finally {
    client.close(force: true);
  }
}
