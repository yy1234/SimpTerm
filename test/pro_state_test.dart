import 'package:flutter_test/flutter_test.dart';
import 'package:simptem/features/pro/application/pro_state.dart';

void main() {
  test('default pro is false', () {
    final p = ProState.initial();
    expect(p.isPro, false);
  });
}
