import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    dartOptions: DartOptions(),
    kotlinOut:
        'android/src/main/kotlin/dev/yourname/flutter_app_usage_kit/Messages.g.kt',
    kotlinOptions: KotlinOptions(
      package: 'dev.yourname.flutter_app_usage_kit',
    ),
  ),
)

// ---------------------------------------------------------------------------
// Data transfer objects — primitives only, no custom types.
// ---------------------------------------------------------------------------

/// Aggregated foreground usage for a single app.
class KitUsageInfo {
  /// Creates a [KitUsageInfo].
  KitUsageInfo({
    required this.packageName,
    required this.totalForegroundTimeMs,
    this.firstTimestampMs,
    this.lastTimestampMs,
    this.lastTimeUsedMs,
    required this.launchCount,
  });

  /// App package name.
  String packageName;

  /// Total foreground time in milliseconds.
  int totalForegroundTimeMs;

  /// Epoch ms of first recorded event; null if none.
  int? firstTimestampMs;

  /// Epoch ms of last recorded event; null if none.
  int? lastTimestampMs;

  /// Epoch ms of last time the app was used; null if unavailable.
  int? lastTimeUsedMs;

  /// Number of launches (0 on API < 28).
  int launchCount;
}

/// A single discrete usage event.
class KitUsageEvent {
  /// Creates a [KitUsageEvent].
  KitUsageEvent({
    required this.packageName,
    required this.type,
    required this.timestampMs,
    this.className,
  });

  /// App package name.
  String packageName;

  /// Event type encoded as the [UsageEventType] enum name string.
  String type;

  /// Epoch ms when the event occurred.
  int timestampMs;

  /// Activity class name, if available.
  String? className;
}

/// Metadata for an installed application.
class KitAppInfo {
  /// Creates a [KitAppInfo].
  KitAppInfo({
    required this.packageName,
    required this.appName,
    required this.isSystemApp,
    this.iconPng,
    this.versionName,
  });

  /// App package name.
  String packageName;

  /// Human-readable app label.
  String appName;

  /// Whether this is a system application.
  bool isSystemApp;

  /// PNG-encoded launcher icon; null when not requested.
  Uint8List? iconPng;

  /// Version name from the manifest.
  String? versionName;
}

// ---------------------------------------------------------------------------
// Host API — called from Dart, implemented in Kotlin.
// ---------------------------------------------------------------------------

/// Plugin API implemented natively and called from Dart.
@HostApi()
abstract class AppUsageKitHostApi {
  /// Returns true if PACKAGE_USAGE_STATS permission is granted.
  @async
  bool hasPermission();

  /// Launches the system Usage Access settings screen.
  @async
  void openPermissionSettings();

  /// Returns true when running on a supported Android version.
  @async
  bool isSupported();

  /// Queries aggregated usage stats for [startMs]–[endMs].
  ///
  /// [interval] is a [UsageInterval] enum name string.
  @async
  List<KitUsageInfo> queryUsageStats(
    int startMs,
    int endMs,
    String interval,
  );

  /// Queries individual fg/bg events for [startMs]–[endMs].
  ///
  /// [packageFilter] limits results to the listed packages when non-null.
  @async
  List<KitUsageEvent> queryEvents(
    int startMs,
    int endMs,
    List<String?>? packageFilter,
  );

  /// Returns metadata for [packageName], or null if not found.
  @async
  KitAppInfo? getAppInfo(String packageName, bool includeIcon);

  /// Returns metadata for all installed apps.
  @async
  List<KitAppInfo> getInstalledApps(bool includeIcons, bool includeSystemApps);
}
