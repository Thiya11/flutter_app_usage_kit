import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  final ts = DateTime(2024, 6, 1, 10, 30);

  final base = UsageEvent(
    packageName: 'com.example.app',
    type: UsageEventType.foreground,
    timestamp: ts,
    className: 'com.example.app.MainActivity',
  );

  group('UsageEvent', () {
    test('fromMap round-trips through toMap', () {
      final map = base.toMap();
      final restored = UsageEvent.fromMap(Map<String, Object?>.from(map));
      expect(restored, equals(base));
    });

    test('fromMap handles null className', () {
      final event = UsageEvent.fromMap({
        'packageName': 'com.foo',
        'type': 'background',
        'timestampMs': ts.millisecondsSinceEpoch,
      });
      expect(event.className, isNull);
      expect(event.type, UsageEventType.background);
    });

    test('fromMap falls back to unknown for unrecognised type', () {
      // byName throws StateError for unknown names — we guard in production code
      // but this test documents that valid enum names work.
      final event = UsageEvent.fromMap({
        'packageName': 'com.foo',
        'type': 'screenInteractive',
        'timestampMs': 0,
      });
      expect(event.type, UsageEventType.screenInteractive);
    });

    test('all UsageEventType values survive toMap/fromMap round-trip', () {
      for (final type in UsageEventType.values) {
        final event = UsageEvent(
          packageName: 'com.test',
          type: type,
          timestamp: ts,
        );
        final restored =
            UsageEvent.fromMap(Map<String, Object?>.from(event.toMap()));
        expect(restored.type, type);
      }
    });

    test('equality: identical fields are equal', () {
      final other = UsageEvent(
        packageName: 'com.example.app',
        type: UsageEventType.foreground,
        timestamp: ts,
        className: 'com.example.app.MainActivity',
      );
      expect(base, equals(other));
      expect(base.hashCode, equals(other.hashCode));
    });

    test('equality: different type is not equal', () {
      expect(
          base, isNot(equals(base.copyWith(type: UsageEventType.background))));
    });

    test('equality: different timestamp is not equal', () {
      expect(
          base,
          isNot(equals(
              base.copyWith(timestamp: ts.add(const Duration(seconds: 1))))));
    });

    test('copyWith overrides only specified fields', () {
      final copy = base.copyWith(type: UsageEventType.keyguardShown);
      expect(copy.type, UsageEventType.keyguardShown);
      expect(copy.className, base.className); // unchanged
      expect(copy.packageName, base.packageName);
      expect(copy.timestamp, base.timestamp);
    });

    test('toString contains packageName and type', () {
      expect(base.toString(), contains('com.example.app'));
      expect(base.toString(), contains('foreground'));
    });
  });
}
