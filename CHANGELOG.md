## 0.1.0

* Initial release.
* Query per-app foreground usage statistics via `AppUsageKit.queryUsageStats`.
* Query discrete usage events (foreground, background, screen, keyguard) via `AppUsageKit.queryEvents`.
* List installed apps with metadata and optional PNG icon via `AppUsageKit.getInstalledApps` / `getAppInfo`.
* Permission helpers: `hasPermission` and `openPermissionSettings`.
* Type-safe Dart↔Kotlin bridge via Pigeon (no `dynamic` in public API).
* Requires Android API 21+. Throws `UnsupportedPlatformException` on non-Android platforms.
