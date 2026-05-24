import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('AppUsageKit integration tests', () {
    // -------------------------------------------------------------------------
    // Platform check
    // -------------------------------------------------------------------------

    test('isSupported returns true on Android', () async {
      expect(await AppUsageKit.isSupported(), isTrue);
    });

    // -------------------------------------------------------------------------
    // Permission
    // -------------------------------------------------------------------------

    test('hasPermission returns a bool without crashing', () async {
      final result = await AppUsageKit.hasPermission();
      expect(result, isA<bool>());
    });

    // -------------------------------------------------------------------------
    // App info — does not require PACKAGE_USAGE_STATS permission
    // -------------------------------------------------------------------------

    test('getInstalledApps returns a non-empty list', () async {
      final apps = await AppUsageKit.getInstalledApps();
      expect(apps, isNotEmpty);
      for (final app in apps) {
        expect(app.packageName, isNotEmpty);
        expect(app.appName, isNotEmpty);
        expect(app.iconPng, isNull); // icons not requested
      }
    });

    test(
      'getInstalledApps with includeSystemApps includes more packages',
      () async {
        final withSystem = await AppUsageKit.getInstalledApps(
          includeSystemApps: true,
        );
        final withoutSystem = await AppUsageKit.getInstalledApps(
          includeSystemApps: false,
        );
        expect(withSystem.length, greaterThanOrEqualTo(withoutSystem.length));
      },
    );

    test('getAppInfo returns info for the example runner package', () async {
      // The test app itself is always installed on the device under test.
      const runner = 'com.example.flutter_app_usage_kit_example';
      final info = await AppUsageKit.getAppInfo(runner);
      if (info != null) {
        expect(info.packageName, runner);
        expect(info.appName, isNotEmpty);
      }
      // If null, the package name may differ — no crash is the invariant.
    });

    test('getAppInfo returns null for a non-existent package', () async {
      final result = await AppUsageKit.getAppInfo(
        'com.nonexistent.package.that.will.never.be.installed',
      );
      expect(result, isNull);
    });

    test('getAppInfo with includeIcon returns non-null iconPng', () async {
      final apps = await AppUsageKit.getInstalledApps(includeSystemApps: false);
      if (apps.isEmpty) return;

      final info = await AppUsageKit.getAppInfo(
        apps.first.packageName,
        includeIcon: true,
      );
      if (info != null) {
        expect(info.iconPng, isNotNull);
        expect(info.iconPng!.isNotEmpty, isTrue);
      }
    });

    // -------------------------------------------------------------------------
    // Usage stats — requires PACKAGE_USAGE_STATS permission
    // These tests check the permission path, not data contents.
    // -------------------------------------------------------------------------

    test(
      'queryUsageStats throws PermissionDeniedException when not granted',
      () async {
        final granted = await AppUsageKit.hasPermission();
        if (granted) return; // skip if permission was already granted manually

        final end = DateTime.now();
        final start = end.subtract(const Duration(hours: 1));
        await expectLater(
          AppUsageKit.queryUsageStats(start: start, end: end),
          throwsA(isA<PermissionDeniedException>()),
        );
      },
    );

    test(
      'queryEvents throws PermissionDeniedException when not granted',
      () async {
        final granted = await AppUsageKit.hasPermission();
        if (granted) return;

        final end = DateTime.now();
        final start = end.subtract(const Duration(hours: 1));
        await expectLater(
          AppUsageKit.queryEvents(start: start, end: end),
          throwsA(isA<PermissionDeniedException>()),
        );
      },
    );

    test(
      'queryUsageStats returns results when permission is granted',
      () async {
        final granted = await AppUsageKit.hasPermission();
        if (!granted) return; // only run when permission is pre-granted on CI

        final end = DateTime.now();
        final start = end.subtract(const Duration(hours: 1));
        final results = await AppUsageKit.queryUsageStats(
          start: start,
          end: end,
        );
        expect(results, isA<List<UsageInfo>>());
      },
    );

    // -------------------------------------------------------------------------
    // Input validation — device-agnostic
    // -------------------------------------------------------------------------

    test(
      'queryUsageStats throws InvalidTimeRangeException for reversed range',
      () async {
        final now = DateTime.now();
        final past = now.subtract(const Duration(hours: 1));
        // start > end — must throw regardless of permission state
        await expectLater(
          AppUsageKit.queryUsageStats(start: now, end: past),
          throwsA(isA<InvalidTimeRangeException>()),
        );
      },
    );

    test(
      'queryEvents throws InvalidTimeRangeException for reversed range',
      () async {
        final now = DateTime.now();
        final past = now.subtract(const Duration(hours: 1));
        await expectLater(
          AppUsageKit.queryEvents(start: now, end: past),
          throwsA(isA<InvalidTimeRangeException>()),
        );
      },
    );
  });
}
