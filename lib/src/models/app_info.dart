import 'dart:collection';
import 'dart:typed_data';

/// Metadata about an installed application.
class AppInfo {
  /// Creates an [AppInfo] record.
  const AppInfo({
    required this.packageName,
    required this.appName,
    required this.isSystemApp,
    this.iconPng,
    this.versionName,
  });

  /// The app's package name, e.g. `com.example.myapp`.
  final String packageName;

  /// Human-readable application label as reported by the OS.
  final String appName;

  /// PNG-encoded launcher icon bytes, or `null` if not requested or unavailable.
  final Uint8List? iconPng;

  /// Whether this is a system application.
  final bool isSystemApp;

  /// Version name string from the app's manifest (e.g. `"1.4.2"`), if available.
  final String? versionName;

  /// Creates an [AppInfo] from a plain [Map] (as returned by the platform).
  factory AppInfo.fromMap(Map<String, Object?> map) {
    final rawIcon = map['iconPng'];
    return AppInfo(
      packageName: map['packageName'] as String,
      appName: map['appName'] as String,
      isSystemApp: (map['isSystemApp'] as bool?) ?? false,
      iconPng:
          rawIcon == null ? null : Uint8List.fromList(rawIcon as List<int>),
      versionName: map['versionName'] as String?,
    );
  }

  /// Serialises this instance to a plain [Map].
  Map<String, Object?> toMap() => UnmodifiableMapView({
        'packageName': packageName,
        'appName': appName,
        'isSystemApp': isSystemApp,
        'iconPng': iconPng,
        'versionName': versionName,
      });

  /// Returns a copy of this instance with the specified fields overridden.
  AppInfo copyWith({
    String? packageName,
    String? appName,
    Uint8List? iconPng,
    bool? isSystemApp,
    String? versionName,
  }) =>
      AppInfo(
        packageName: packageName ?? this.packageName,
        appName: appName ?? this.appName,
        iconPng: iconPng ?? this.iconPng,
        isSystemApp: isSystemApp ?? this.isSystemApp,
        versionName: versionName ?? this.versionName,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppInfo &&
          runtimeType == other.runtimeType &&
          packageName == other.packageName &&
          appName == other.appName &&
          isSystemApp == other.isSystemApp &&
          versionName == other.versionName;

  @override
  int get hashCode =>
      Object.hash(packageName, appName, isSystemApp, versionName);

  @override
  String toString() => 'AppInfo(packageName: $packageName, appName: $appName, '
      'isSystemApp: $isSystemApp, versionName: $versionName)';
}
