import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app_usage_kit/flutter_app_usage_kit.dart';
import 'package:flutter_app_usage_kit/src/messages.g.dart';

// Hand-written fake that avoids needing a real BinaryMessenger in host tests.
class _FakeApi extends AppUsageKitHostApi {
  bool permissionResult = false;
  bool isSupportedResult = true;
  List<KitUsageInfo> usageStatsResult = [];
  List<KitUsageEvent> eventsResult = [];
  KitAppInfo? appInfoResult;
  List<KitAppInfo> installedAppsResult = [];

  // Captured call args for assertion.
  String? lastQueryInterval;
  List<String?>? lastPackageFilter;
  String? lastGetAppInfoPackage;
  bool? lastGetAppInfoIncludeIcon;
  bool? lastGetInstalledAppsIncludeIcons;
  bool? lastGetInstalledAppsIncludeSystem;

  @override
  Future<bool> hasPermission() async => permissionResult;

  @override
  Future<void> openPermissionSettings() async {}

  @override
  Future<bool> isSupported() async => isSupportedResult;

  @override
  Future<List<KitUsageInfo>> queryUsageStats(
    int startMs,
    int endMs,
    String interval,
  ) async {
    lastQueryInterval = interval;
    return usageStatsResult;
  }

  @override
  Future<List<KitUsageEvent>> queryEvents(
    int startMs,
    int endMs,
    List<String?>? packageFilter,
  ) async {
    lastPackageFilter = packageFilter;
    return eventsResult;
  }

  @override
  Future<KitAppInfo?> getAppInfo(String packageName, bool includeIcon) async {
    lastGetAppInfoPackage = packageName;
    lastGetAppInfoIncludeIcon = includeIcon;
    return appInfoResult;
  }

  @override
  Future<List<KitAppInfo>> getInstalledApps(
    bool includeIcons,
    bool includeSystemApps,
  ) async {
    lastGetInstalledAppsIncludeIcons = includeIcons;
    lastGetInstalledAppsIncludeSystem = includeSystemApps;
    return installedAppsResult;
  }
}

void main() {
  late _FakeApi fakeApi;

  final start = DateTime(2024, 1, 1);
  final end = DateTime(2024, 1, 2);

  setUp(() {
    fakeApi = _FakeApi();
    AppUsageKit.apiForTesting = fakeApi;
    AppUsageKit.platformIsAndroid = () => true;
  });

  tearDown(() {
    AppUsageKit.platformIsAndroid = () => false;
  });

  // ---------------------------------------------------------------------------
  // isSupported
  // ---------------------------------------------------------------------------

  group('isSupported', () {
    test('returns false on non-Android without calling API', () async {
      AppUsageKit.platformIsAndroid = () => false;
      expect(await AppUsageKit.isSupported(), isFalse);
    });

    test('delegates to API on Android and returns true', () async {
      fakeApi.isSupportedResult = true;
      expect(await AppUsageKit.isSupported(), isTrue);
    });

    test('delegates to API on Android and returns false', () async {
      fakeApi.isSupportedResult = false;
      expect(await AppUsageKit.isSupported(), isFalse);
    });
  });

  // ---------------------------------------------------------------------------
  // hasPermission
  // ---------------------------------------------------------------------------

  group('hasPermission', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.hasPermission(),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('returns false when permission denied', () async {
      fakeApi.permissionResult = false;
      expect(await AppUsageKit.hasPermission(), isFalse);
    });

    test('returns true when permission granted', () async {
      fakeApi.permissionResult = true;
      expect(await AppUsageKit.hasPermission(), isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // openPermissionSettings
  // ---------------------------------------------------------------------------

  group('openPermissionSettings', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.openPermissionSettings(),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('completes normally on Android', () async {
      await expectLater(AppUsageKit.openPermissionSettings(), completes);
    });
  });

  // ---------------------------------------------------------------------------
  // queryUsageStats
  // ---------------------------------------------------------------------------

  group('queryUsageStats', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.queryUsageStats(start: start, end: end),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('throws InvalidTimeRangeException when start equals end', () {
      final now = DateTime(2024);
      expect(
        AppUsageKit.queryUsageStats(start: now, end: now),
        throwsA(isA<InvalidTimeRangeException>()),
      );
    });

    test('throws InvalidTimeRangeException when start is after end', () {
      expect(
        AppUsageKit.queryUsageStats(start: end, end: start),
        throwsA(isA<InvalidTimeRangeException>()),
      );
    });

    test('throws PermissionDeniedException when permission not granted', () {
      fakeApi.permissionResult = false;
      expect(
        AppUsageKit.queryUsageStats(start: start, end: end),
        throwsA(isA<PermissionDeniedException>()),
      );
    });

    test('returns empty list when API returns empty', () async {
      fakeApi.permissionResult = true;
      final result = await AppUsageKit.queryUsageStats(start: start, end: end);
      expect(result, isEmpty);
    });

    test('passes interval name to API', () async {
      fakeApi.permissionResult = true;
      await AppUsageKit.queryUsageStats(
        start: start,
        end: end,
        interval: UsageInterval.daily,
      );
      expect(fakeApi.lastQueryInterval, 'daily');
    });

    test('default interval is bestFit', () async {
      fakeApi.permissionResult = true;
      await AppUsageKit.queryUsageStats(start: start, end: end);
      expect(fakeApi.lastQueryInterval, 'bestFit');
    });

    test('maps KitUsageInfo fields to UsageInfo correctly', () async {
      fakeApi.permissionResult = true;
      fakeApi.usageStatsResult = [
        KitUsageInfo(
          packageName: 'com.example',
          totalForegroundTimeMs: 90000,
          firstTimestampMs: 1000,
          lastTimestampMs: 2000,
          lastTimeUsedMs: 1500,
          launchCount: 7,
        ),
      ];

      final result = await AppUsageKit.queryUsageStats(start: start, end: end);
      expect(result, hasLength(1));

      final info = result.first;
      expect(info.packageName, 'com.example');
      expect(info.totalForegroundTime, const Duration(milliseconds: 90000));
      expect(info.firstTimestamp, DateTime.fromMillisecondsSinceEpoch(1000));
      expect(info.lastTimestamp, DateTime.fromMillisecondsSinceEpoch(2000));
      expect(info.lastTimeUsed, DateTime.fromMillisecondsSinceEpoch(1500));
      expect(info.launchCount, 7);
    });

    test('null timestamps map to null in UsageInfo', () async {
      fakeApi.permissionResult = true;
      fakeApi.usageStatsResult = [
        KitUsageInfo(
          packageName: 'com.example',
          totalForegroundTimeMs: 0,
          launchCount: 0,
        ),
      ];

      final result = await AppUsageKit.queryUsageStats(start: start, end: end);
      final info = result.first;
      expect(info.firstTimestamp, isNull);
      expect(info.lastTimestamp, isNull);
      expect(info.lastTimeUsed, isNull);
    });

    test('maps multiple results', () async {
      fakeApi.permissionResult = true;
      fakeApi.usageStatsResult = [
        KitUsageInfo(
          packageName: 'com.a',
          totalForegroundTimeMs: 1000,
          launchCount: 1,
        ),
        KitUsageInfo(
          packageName: 'com.b',
          totalForegroundTimeMs: 2000,
          launchCount: 2,
        ),
      ];

      final result = await AppUsageKit.queryUsageStats(start: start, end: end);
      expect(result, hasLength(2));
      expect(result[0].packageName, 'com.a');
      expect(result[1].packageName, 'com.b');
    });
  });

  // ---------------------------------------------------------------------------
  // queryEvents
  // ---------------------------------------------------------------------------

  group('queryEvents', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.queryEvents(start: start, end: end),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('throws InvalidTimeRangeException when start >= end', () {
      expect(
        AppUsageKit.queryEvents(start: end, end: start),
        throwsA(isA<InvalidTimeRangeException>()),
      );
    });

    test('throws PermissionDeniedException when permission not granted', () {
      fakeApi.permissionResult = false;
      expect(
        AppUsageKit.queryEvents(start: start, end: end),
        throwsA(isA<PermissionDeniedException>()),
      );
    });

    test('returns empty list when API returns empty', () async {
      fakeApi.permissionResult = true;
      final result = await AppUsageKit.queryEvents(start: start, end: end);
      expect(result, isEmpty);
    });

    test('passes packageFilter to API', () async {
      fakeApi.permissionResult = true;
      await AppUsageKit.queryEvents(
        start: start,
        end: end,
        packageFilter: ['com.example'],
      );
      expect(fakeApi.lastPackageFilter, ['com.example']);
    });

    test('passes null packageFilter when not provided', () async {
      fakeApi.permissionResult = true;
      await AppUsageKit.queryEvents(start: start, end: end);
      expect(fakeApi.lastPackageFilter, isNull);
    });

    test('maps all UsageEventType values', () async {
      fakeApi.permissionResult = true;
      fakeApi.eventsResult = UsageEventType.values.map((t) {
        return KitUsageEvent(
          packageName: 'com.example',
          type: t.name,
          timestampMs: 1000,
        );
      }).toList();

      final result = await AppUsageKit.queryEvents(start: start, end: end);
      expect(result.map((e) => e.type).toList(), UsageEventType.values);
    });

    test('maps KitUsageEvent fields to UsageEvent correctly', () async {
      fakeApi.permissionResult = true;
      fakeApi.eventsResult = [
        KitUsageEvent(
          packageName: 'com.example',
          type: 'foreground',
          timestampMs: 5000,
          className: 'com.example.MainActivity',
        ),
      ];

      final result = await AppUsageKit.queryEvents(start: start, end: end);
      final event = result.first;
      expect(event.packageName, 'com.example');
      expect(event.type, UsageEventType.foreground);
      expect(event.timestamp, DateTime.fromMillisecondsSinceEpoch(5000));
      expect(event.className, 'com.example.MainActivity');
    });

    test('null className maps to null in UsageEvent', () async {
      fakeApi.permissionResult = true;
      fakeApi.eventsResult = [
        KitUsageEvent(
          packageName: 'com.example',
          type: 'background',
          timestampMs: 1000,
        ),
      ];

      final result = await AppUsageKit.queryEvents(start: start, end: end);
      expect(result.first.className, isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // getAppInfo
  // ---------------------------------------------------------------------------

  group('getAppInfo', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.getAppInfo('com.example'),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('returns null when package not found', () async {
      fakeApi.appInfoResult = null;
      final result = await AppUsageKit.getAppInfo('com.missing');
      expect(result, isNull);
    });

    test('passes packageName and includeIcon to API', () async {
      fakeApi.appInfoResult = KitAppInfo(
        packageName: 'com.example',
        appName: 'Example',
        isSystemApp: false,
      );

      await AppUsageKit.getAppInfo('com.example', includeIcon: true);
      expect(fakeApi.lastGetAppInfoPackage, 'com.example');
      expect(fakeApi.lastGetAppInfoIncludeIcon, isTrue);
    });

    test('includeIcon defaults to false', () async {
      fakeApi.appInfoResult = KitAppInfo(
        packageName: 'com.example',
        appName: 'Example',
        isSystemApp: false,
      );

      await AppUsageKit.getAppInfo('com.example');
      expect(fakeApi.lastGetAppInfoIncludeIcon, isFalse);
    });

    test('maps KitAppInfo to AppInfo correctly', () async {
      final iconBytes = Uint8List.fromList([137, 80, 78, 71]);
      fakeApi.appInfoResult = KitAppInfo(
        packageName: 'com.example',
        appName: 'Example App',
        isSystemApp: false,
        iconPng: iconBytes,
        versionName: '2.1.0',
      );

      final result = await AppUsageKit.getAppInfo('com.example');
      expect(result!.packageName, 'com.example');
      expect(result.appName, 'Example App');
      expect(result.isSystemApp, isFalse);
      expect(result.iconPng, iconBytes);
      expect(result.versionName, '2.1.0');
    });

    test('null optional fields map to null', () async {
      fakeApi.appInfoResult = KitAppInfo(
        packageName: 'com.example',
        appName: 'System App',
        isSystemApp: true,
      );

      final result = await AppUsageKit.getAppInfo('com.example');
      expect(result!.iconPng, isNull);
      expect(result.versionName, isNull);
      expect(result.isSystemApp, isTrue);
    });
  });

  // ---------------------------------------------------------------------------
  // getInstalledApps
  // ---------------------------------------------------------------------------

  group('getInstalledApps', () {
    test('throws UnsupportedPlatformException on non-Android', () {
      AppUsageKit.platformIsAndroid = () => false;
      expect(
        AppUsageKit.getInstalledApps(),
        throwsA(isA<UnsupportedPlatformException>()),
      );
    });

    test('returns empty list when no apps', () async {
      fakeApi.installedAppsResult = [];
      expect(await AppUsageKit.getInstalledApps(), isEmpty);
    });

    test('passes includeIcons and includeSystemApps to API', () async {
      await AppUsageKit.getInstalledApps(
        includeIcons: true,
        includeSystemApps: true,
      );
      expect(fakeApi.lastGetInstalledAppsIncludeIcons, isTrue);
      expect(fakeApi.lastGetInstalledAppsIncludeSystem, isTrue);
    });

    test('flags default to false', () async {
      await AppUsageKit.getInstalledApps();
      expect(fakeApi.lastGetInstalledAppsIncludeIcons, isFalse);
      expect(fakeApi.lastGetInstalledAppsIncludeSystem, isFalse);
    });

    test('maps KitAppInfo list to AppInfo list', () async {
      fakeApi.installedAppsResult = [
        KitAppInfo(packageName: 'com.a', appName: 'App A', isSystemApp: false),
        KitAppInfo(packageName: 'com.b', appName: 'App B', isSystemApp: true),
      ];

      final result = await AppUsageKit.getInstalledApps();
      expect(result, hasLength(2));
      expect(result[0].packageName, 'com.a');
      expect(result[0].appName, 'App A');
      expect(result[0].isSystemApp, isFalse);
      expect(result[1].packageName, 'com.b');
      expect(result[1].isSystemApp, isTrue);
    });
  });
}
