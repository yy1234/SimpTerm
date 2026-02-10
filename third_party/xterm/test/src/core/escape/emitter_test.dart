import 'package:flutter_test/flutter_test.dart';
import 'package:xterm/src/core/escape/emitter.dart';

void main() {
  group('EscapeEmitter.cursorPosition', () {
    test('reports 1-based cursor coordinates at origin', () {
      const emitter = EscapeEmitter();

      expect(emitter.cursorPosition(0, 0), '\x1b[1;1R');
    });

    test('reports 1-based cursor coordinates for non-zero values', () {
      const emitter = EscapeEmitter();

      expect(emitter.cursorPosition(9, 4), '\x1b[5;10R');
    });
  });
}
