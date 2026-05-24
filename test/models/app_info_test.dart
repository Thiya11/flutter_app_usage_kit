import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  final icon = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]); // PNG magic bytes

  final base = AppInfo(
    packageName: 'com.example.app',
    appName: 'Example App',
    isSystemApp: false,
    iconPng: icon,
    versionName: '1.2.3',
  );

  group('AppInfo', () {
    test('fromMap round-trips through toMap (with icon)', () {
      final map = base.toMap();
      final restored = AppInfo.fromMap(Map<String, Object?>.from(map));
      expect(restored.packageName, base.packageName);
      expect(restored.appName, base.appName);
      expect(restored.isSystemApp, base.isSystemApp);
      expect(restored.versionName, base.versionName);
    });

    test('fromMap handles null icon and versionName', () {
      final info = AppInfo.fromMap({
        'packageName': 'com.foo',
        'appName': 'Foo',
        'isSystemApp': true,
      });
      expect(info.iconPng, isNull);
      expect(info.versionName, isNull);
      expect(info.isSystemApp, isTrue);
    });

    test('toMap contains all keys', () {
      final map = base.toMap();
      expect(
          map.keys,
          containsAll([
            'packageName',
            'appName',
            'isSystemApp',
            'iconPng',
            'versionName'
          ]));
    });

    test('equality ignores iconPng (not included in == contract)', () {
      final noIcon = base.copyWith(iconPng: Uint8List(0));
      // == does NOT compare iconPng — two records with same metadata are equal
      expect(base, equals(noIcon));
      expect(base.hashCode, equals(noIcon.hashCode));
    });

    test('equality: different packageName is not equal', () {
      expect(base, isNot(equals(base.copyWith(packageName: 'com.other'))));
    });

    test('equality: different appName is not equal', () {
      expect(base, isNot(equals(base.copyWith(appName: 'Other'))));
    });

    test('copyWith overrides only specified fields', () {
      final copy = base.copyWith(versionName: '2.0.0', isSystemApp: true);
      expect(copy.versionName, '2.0.0');
      expect(copy.isSystemApp, isTrue);
      expect(copy.packageName, base.packageName);
      expect(copy.appName, base.appName);
    });

    test('copyWith with no args produces equal instance', () {
      expect(base.copyWith(), equals(base));
    });

    test('toString contains packageName and appName', () {
      expect(base.toString(), contains('com.example.app'));
      expect(base.toString(), contains('Example App'));
    });
  });
}
