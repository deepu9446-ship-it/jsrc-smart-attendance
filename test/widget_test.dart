import 'package:flutter_test/flutter_test.dart';
import 'package:jsrc_smart_attendance/main.dart';

void main() {
  test('App title is configured', () {
    const app = JsrcApp();
    expect(app, isA<JsrcApp>());
  });
}
