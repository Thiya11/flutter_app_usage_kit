import 'dart:io';

import 'package:flutter/foundation.dart';

import 'exceptions.dart';
import 'messages.g.dart';
import 'models/app_info.dart';
import 'models/usage_event.dart';
import 'models/usage_info.dart';
import 'models/usage_interval.dart';

/// Primary entry point for the flutter_app_usage_kit plugin.
///
/// All methods are static. The plugin is Android-only; calling any method on
/// another platform throws [UnsupportedPlatformException] (except
/// [isSupported], which returns `false`).
abstract class AppUsageKit {
  AppUsageKit._();

  static AppUsageKitHostApi _api = AppUsageKitHostApi();

  /// Replaces the underlying Pigeon API for unit testing.
  @visibleForTesting
  static set apiForTesting(AppUsageKitHostApi api) => _api = api;

  /// Overrides the platform check. Set to `() => true` to simulate Android in tests.
  @visibleForTesting
  static bool Function() platformIsAndroid = () => Platform.isAndroid;

  // ---------------------------------------------------------------------------
  // Permission
  // ---------------------------------------------------------------------------

  /// Returns `true` if the `PACKAGE_USAGE_STATS` special permission has been
  /// granted for this app.
  ///
  /// Throws [UnsupportedPlatformException] on non-Android platforms.
  static Future<bool> hasPermission() async {
    _assertAndroid();
    return _api.hasPermission();
  }

  /// Opens the system Usage Access settings screen so the user can grant the
  /// `PACKAGE_USAGE_STATS` permission.
  ///
  /// Throws [UnsupportedPlatformException] on non-Android platforms.
  static Future<void> openPermissionSettings() async {
    _assertAndroid();
    await _api.openPermissionSettings();
  }

  // ---------------------------------------------------------------------------
  // Platform support
  // ---------------------------------------------------------------------------

  /// Returns `true` when running on Android (API 21+).
  ///
  /// Safe to call on any platform — never throws.
  static Future<bool> isSupported() async {
    if (!platformIsAndroid()) return false;
    return _api.isSupported();
  }

  // ---------------------------------------------------------------------------
  // Usage stats
  // ---------------------------------------------------------------------------

  /// Returns aggregated foreground usage statistics for all apps within the
  /// given [start]–[end] window.
  ///
  /// [interval] controls the aggregation bucket size (default [UsageInterval.bestFit]).
  ///
  /// Throws:
  /// - [UnsupportedPlatformException] on non-Android platforms.
  /// - [PermissionDeniedException] if the usage-stats permission is not granted.
  /// - [InvalidTimeRangeException] if [start] is not before [end].
  static Future<List<UsageInfo>> queryUsageStats({
    required DateTime start,
    required DateTime end,
    UsageInterval interval = UsageInterval.bestFit,
  }) async {
    _assertAndroid();
    _assertValidRange(start, end);
    await _assertPermission();

    final raw = await _api.queryUsageStats(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch,
      interval.name,
    );
    return raw.map(_kitUsageInfoToModel).toList();
  }

  /// Returns individual foreground/background events within [start]–[end].
  ///
  /// Pass [packageFilter] to limit results to specific package names.
  ///
  /// Throws:
  /// - [UnsupportedPlatformException] on non-Android platforms.
  /// - [PermissionDeniedException] if the usage-stats permission is not granted.
  /// - [InvalidTimeRangeException] if [start] is not before [end].
  static Future<List<UsageEvent>> queryEvents({
    required DateTime start,
    required DateTime end,
    List<String>? packageFilter,
  }) async {
    _assertAndroid();
    _assertValidRange(start, end);
    await _assertPermission();

    final raw = await _api.queryEvents(
      start.millisecondsSinceEpoch,
      end.millisecondsSinceEpoch,
      packageFilter,
    );
    return raw.map(_kitUsageEventToModel).toList();
  }

  // ---------------------------------------------------------------------------
  // App info
  // ---------------------------------------------------------------------------

  /// Returns metadata for a single installed app, or `null` if not found.
  ///
  /// Set [includeIcon] to `true` to receive PNG icon bytes in [AppInfo.iconPng].
  ///
  /// Throws [UnsupportedPlatformException] on non-Android platforms.
  static Future<AppInfo?> getAppInfo(
    String packageName, {
    bool includeIcon = false,
  }) async {
    _assertAndroid();
    final raw = await _api.getAppInfo(packageName, includeIcon);
    if (raw == null) return null;
    return _kitAppInfoToModel(raw);
  }

  /// Returns metadata for all installed applications.
  ///
  /// Set [includeIcons] to include PNG icon bytes (memory-intensive).
  /// Set [includeSystemApps] to include system apps (large list).
  ///
  /// Throws [UnsupportedPlatformException] on non-Android platforms.
  static Future<List<AppInfo>> getInstalledApps({
    bool includeIcons = false,
    bool includeSystemApps = false,
  }) async {
    _assertAndroid();
    final raw = await _api.getInstalledApps(includeIcons, includeSystemApps);
    return raw.map(_kitAppInfoToModel).toList();
  }

  // ---------------------------------------------------------------------------
  // Mapping helpers
  // ---------------------------------------------------------------------------

  static UsageInfo _kitUsageInfoToModel(KitUsageInfo k) => UsageInfo(
        packageName: k.packageName,
        totalForegroundTime: Duration(milliseconds: k.totalForegroundTimeMs),
        firstTimestamp: k.firstTimestampMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(k.firstTimestampMs!),
        lastTimestamp: k.lastTimestampMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(k.lastTimestampMs!),
        lastTimeUsed: k.lastTimeUsedMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(k.lastTimeUsedMs!),
        launchCount: k.launchCount,
      );

  static UsageEvent _kitUsageEventToModel(KitUsageEvent k) {
    final type = UsageEventType.values.byName(k.type);
    return UsageEvent(
      packageName: k.packageName,
      type: type,
      timestamp: DateTime.fromMillisecondsSinceEpoch(k.timestampMs),
      className: k.className,
    );
  }

  static AppInfo _kitAppInfoToModel(KitAppInfo k) => AppInfo(
        packageName: k.packageName,
        appName: k.appName,
        isSystemApp: k.isSystemApp,
        iconPng: k.iconPng,
        versionName: k.versionName,
      );

  // ---------------------------------------------------------------------------
  // Private guards
  // ---------------------------------------------------------------------------

  static void _assertAndroid() {
    if (!platformIsAndroid()) throw const UnsupportedPlatformException();
  }

  static void _assertValidRange(DateTime start, DateTime end) {
    if (!start.isBefore(end)) throw const InvalidTimeRangeException();
  }

  static Future<void> _assertPermission() async {
    final granted = await hasPermission();
    if (!granted) throw const PermissionDeniedException();
  }
}
