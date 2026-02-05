import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('dark theme text uses light color', () {
    final color = AppTheme.dark().textTheme.bodyMedium?.color;
    expect(color, isNotNull);
    expect(color!.computeLuminance(), greaterThan(0.6));
  });
}
