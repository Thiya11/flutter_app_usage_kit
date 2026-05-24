import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  group('UsageInterval', () {
    test('has exactly 5 values', () {
      expect(UsageInterval.values.length, 5);
    });

    test('all values have stable names for serialisation', () {
      expect(UsageInterval.daily.name, 'daily');
      expect(UsageInterval.weekly.name, 'weekly');
      expect(UsageInterval.monthly.name, 'monthly');
      expect(UsageInterval.yearly.name, 'yearly');
      expect(UsageInterval.bestFit.name, 'bestFit');
    });

    test('byName round-trip works for all values', () {
      for (final v in UsageInterval.values) {
        expect(UsageInterval.values.byName(v.name), v);
      }
    });
  });
}
