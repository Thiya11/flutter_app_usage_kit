import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  final now = DateTime(2024, 6, 1, 12);
  final earlier = DateTime(2024, 6, 1, 8);
  final later = DateTime(2024, 6, 1, 18);

  final base = UsageInfo(
    packageName: 'com.example.app',
    totalForegroundTime: const Duration(minutes: 42),
    firstTimestamp: earlier,
    lastTimestamp: later,
    lastTimeUsed: now,
    launchCount: 5,
  );

  group('UsageInfo', () {
    test('fromMap round-trips through toMap', () {
      final map = base.toMap();
      final restored = UsageInfo.fromMap(Map<String, Object?>.from(map));
      expect(restored, equals(base));
    });

    test('fromMap handles null optional fields', () {
      final info = UsageInfo.fromMap({
        'packageName': 'com.foo',
        'totalForegroundTimeMs': 0,
      });
      expect(info.firstTimestamp, isNull);
      expect(info.lastTimestamp, isNull);
      expect(info.lastTimeUsed, isNull);
      expect(info.launchCount, 0);
    });

    test('toMap contains all keys', () {
      final map = base.toMap();
      expect(
          map.keys,
          containsAll([
            'packageName',
            'totalForegroundTimeMs',
            'firstTimestamp',
            'lastTimestamp',
            'lastTimeUsed',
            'launchCount'
          ]));
    });

    test('equality: identical fields are equal', () {
      final other = UsageInfo(
        packageName: 'com.example.app',
        totalForegroundTime: const Duration(minutes: 42),
        firstTimestamp: earlier,
        lastTimestamp: later,
        lastTimeUsed: now,
        launchCount: 5,
      );
      expect(base, equals(other));
      expect(base.hashCode, equals(other.hashCode));
    });

    test('equality: different packageName is not equal', () {
      final other = base.copyWith(packageName: 'com.other');
      expect(base, isNot(equals(other)));
    });

    test('equality: different duration is not equal', () {
      final other =
          base.copyWith(totalForegroundTime: const Duration(hours: 1));
      expect(base, isNot(equals(other)));
    });

    test('copyWith overrides only specified fields', () {
      final copy = base.copyWith(launchCount: 99);
      expect(copy.launchCount, 99);
      expect(copy.packageName, base.packageName);
      expect(copy.totalForegroundTime, base.totalForegroundTime);
      expect(copy.firstTimestamp, base.firstTimestamp);
    });

    test('copyWith with no args produces equal instance', () {
      expect(base.copyWith(), equals(base));
    });

    test('toString contains packageName', () {
      expect(base.toString(), contains('com.example.app'));
    });
  });
}
