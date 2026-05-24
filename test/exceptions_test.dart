import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  group('PermissionDeniedException', () {
    test('has default message', () {
      const e = PermissionDeniedException();
      expect(e.message, isNotEmpty);
      expect(e.toString(), contains('PermissionDeniedException'));
    });

    test('accepts custom message', () {
      const e = PermissionDeniedException('custom');
      expect(e.message, 'custom');
    });

    test('is an Exception', () {
      expect(const PermissionDeniedException(), isA<Exception>());
    });
  });

  group('UnsupportedPlatformException', () {
    test('has default message', () {
      const e = UnsupportedPlatformException();
      expect(e.message, isNotEmpty);
      expect(e.toString(), contains('UnsupportedPlatformException'));
    });

    test('is an Exception', () {
      expect(const UnsupportedPlatformException(), isA<Exception>());
    });
  });

  group('InvalidTimeRangeException', () {
    test('has default message', () {
      const e = InvalidTimeRangeException();
      expect(e.message, isNotEmpty);
      expect(e.toString(), contains('InvalidTimeRangeException'));
    });

    test('is an Exception', () {
      expect(const InvalidTimeRangeException(), isA<Exception>());
    });
  });
}
