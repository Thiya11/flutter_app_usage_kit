/// Thrown when the app lacks the `PACKAGE_USAGE_STATS` special permission.
///
/// Direct the user to [AppUsageKit.openPermissionSettings] to grant it.
class PermissionDeniedException implements Exception {
  /// Creates a [PermissionDeniedException] with an optional [message].
  const PermissionDeniedException(
      [this.message = 'Usage stats permission not granted']);

  /// Human-readable description of the error.
  final String message;

  @override
  String toString() => 'PermissionDeniedException: $message';
}

/// Thrown when the plugin is called on a non-Android platform.
class UnsupportedPlatformException implements Exception {
  /// Creates an [UnsupportedPlatformException] with an optional [message].
  const UnsupportedPlatformException(
      [this.message = 'flutter_app_usage_kit is Android-only']);

  /// Human-readable description of the error.
  final String message;

  @override
  String toString() => 'UnsupportedPlatformException: $message';
}

/// Thrown when [start] is after [end] or the range is otherwise invalid.
class InvalidTimeRangeException implements Exception {
  /// Creates an [InvalidTimeRangeException].
  const InvalidTimeRangeException([this.message = 'start must be before end']);

  /// Human-readable description of the error.
  final String message;

  @override
  String toString() => 'InvalidTimeRangeException: $message';
}
