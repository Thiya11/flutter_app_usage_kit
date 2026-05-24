import 'dart:collection';

/// Aggregated usage statistics for a single app over a queried time window.
class UsageInfo {
  /// Creates a [UsageInfo] record.
  const UsageInfo({
    required this.packageName,
    required this.totalForegroundTime,
    this.firstTimestamp,
    this.lastTimestamp,
    this.lastTimeUsed,
    this.launchCount = 0,
  });

  /// The app's package name, e.g. `com.example.myapp`.
  final String packageName;

  /// Total time the app spent in the foreground during the queried window.
  final Duration totalForegroundTime;

  /// Timestamp of the first usage event recorded in the queried window.
  final DateTime? firstTimestamp;

  /// Timestamp of the last usage event recorded in the queried window.
  final DateTime? lastTimestamp;

  /// Timestamp of the last time the app was used (across all time, not just
  /// the queried window — mirrors `UsageStats.getLastTimeUsed`).
  final DateTime? lastTimeUsed;

  /// Number of times the app was launched.
  ///
  /// Only populated on Android API 28+; returns 0 on older devices.
  final int launchCount;

  /// Creates a [UsageInfo] from a plain [Map] (as returned by the platform).
  factory UsageInfo.fromMap(Map<String, Object?> map) {
    final rawFirst = map['firstTimestamp'];
    final rawLast = map['lastTimestamp'];
    final rawUsed = map['lastTimeUsed'];
    return UsageInfo(
      packageName: map['packageName'] as String,
      totalForegroundTime:
          Duration(milliseconds: (map['totalForegroundTimeMs'] as int?) ?? 0),
      firstTimestamp: rawFirst == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(rawFirst as int),
      lastTimestamp: rawLast == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(rawLast as int),
      lastTimeUsed: rawUsed == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(rawUsed as int),
      launchCount: (map['launchCount'] as int?) ?? 0,
    );
  }

  /// Serialises this instance to a plain [Map].
  Map<String, Object?> toMap() => UnmodifiableMapView({
        'packageName': packageName,
        'totalForegroundTimeMs': totalForegroundTime.inMilliseconds,
        'firstTimestamp': firstTimestamp?.millisecondsSinceEpoch,
        'lastTimestamp': lastTimestamp?.millisecondsSinceEpoch,
        'lastTimeUsed': lastTimeUsed?.millisecondsSinceEpoch,
        'launchCount': launchCount,
      });

  /// Returns a copy of this instance with the specified fields overridden.
  UsageInfo copyWith({
    String? packageName,
    Duration? totalForegroundTime,
    DateTime? firstTimestamp,
    DateTime? lastTimestamp,
    DateTime? lastTimeUsed,
    int? launchCount,
  }) =>
      UsageInfo(
        packageName: packageName ?? this.packageName,
        totalForegroundTime: totalForegroundTime ?? this.totalForegroundTime,
        firstTimestamp: firstTimestamp ?? this.firstTimestamp,
        lastTimestamp: lastTimestamp ?? this.lastTimestamp,
        lastTimeUsed: lastTimeUsed ?? this.lastTimeUsed,
        launchCount: launchCount ?? this.launchCount,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsageInfo &&
          runtimeType == other.runtimeType &&
          packageName == other.packageName &&
          totalForegroundTime == other.totalForegroundTime &&
          firstTimestamp == other.firstTimestamp &&
          lastTimestamp == other.lastTimestamp &&
          lastTimeUsed == other.lastTimeUsed &&
          launchCount == other.launchCount;

  @override
  int get hashCode => Object.hash(
        packageName,
        totalForegroundTime,
        firstTimestamp,
        lastTimestamp,
        lastTimeUsed,
        launchCount,
      );

  @override
  String toString() => 'UsageInfo(packageName: $packageName, '
      'totalForegroundTime: $totalForegroundTime, '
      'firstTimestamp: $firstTimestamp, '
      'lastTimestamp: $lastTimestamp, '
      'lastTimeUsed: $lastTimeUsed, '
      'launchCount: $launchCount)';
}
