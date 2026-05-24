import 'dart:collection';

/// Type of a discrete usage event recorded by Android's UsageStatsManager.
enum UsageEventType {
  /// App moved to foreground (`ACTIVITY_RESUMED`, event type 1).
  foreground,

  /// App moved to background (`ACTIVITY_PAUSED`, event type 2).
  background,

  /// Screen became interactive (`SCREEN_INTERACTIVE`, event type 15).
  screenInteractive,

  /// Screen became non-interactive (`SCREEN_NON_INTERACTIVE`, event type 16).
  screenNonInteractive,

  /// Keyguard (lock screen) shown (`KEYGUARD_SHOWN`, event type 17).
  keyguardShown,

  /// Keyguard dismissed (`KEYGUARD_HIDDEN`, event type 18).
  keyguardHidden,

  /// Any event type not explicitly mapped above.
  unknown,
}

/// A single discrete usage event reported by Android's UsageStatsManager.
class UsageEvent {
  /// Creates a [UsageEvent].
  const UsageEvent({
    required this.packageName,
    required this.type,
    required this.timestamp,
    this.className,
  });

  /// The app's package name associated with this event.
  final String packageName;

  /// The type of usage event.
  final UsageEventType type;

  /// When the event occurred.
  final DateTime timestamp;

  /// The activity class name, if available (null for system-level events).
  final String? className;

  /// Creates a [UsageEvent] from a plain [Map] (as returned by the platform).
  factory UsageEvent.fromMap(Map<String, Object?> map) => UsageEvent(
        packageName: map['packageName'] as String,
        type: UsageEventType.values.byName(
          (map['type'] as String?) ?? UsageEventType.unknown.name,
        ),
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (map['timestampMs'] as int?) ?? 0,
        ),
        className: map['className'] as String?,
      );

  /// Serialises this instance to a plain [Map].
  Map<String, Object?> toMap() => UnmodifiableMapView({
        'packageName': packageName,
        'type': type.name,
        'timestampMs': timestamp.millisecondsSinceEpoch,
        'className': className,
      });

  /// Returns a copy of this instance with the specified fields overridden.
  UsageEvent copyWith({
    String? packageName,
    UsageEventType? type,
    DateTime? timestamp,
    String? className,
  }) =>
      UsageEvent(
        packageName: packageName ?? this.packageName,
        type: type ?? this.type,
        timestamp: timestamp ?? this.timestamp,
        className: className ?? this.className,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsageEvent &&
          runtimeType == other.runtimeType &&
          packageName == other.packageName &&
          type == other.type &&
          timestamp == other.timestamp &&
          className == other.className;

  @override
  int get hashCode => Object.hash(packageName, type, timestamp, className);

  @override
  String toString() => 'UsageEvent(packageName: $packageName, type: $type, '
      'timestamp: $timestamp, className: $className)';
}
