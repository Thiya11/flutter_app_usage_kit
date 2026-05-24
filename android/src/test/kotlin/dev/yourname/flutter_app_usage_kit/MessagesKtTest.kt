package dev.yourname.flutter_app_usage_kit

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

internal class MessagesKtTest {

    // KitUsageInfo ---------------------------------------------------------------

    @Test
    fun `KitUsageInfo toList and fromList round-trip with all fields`() {
        val original = KitUsageInfo(
            packageName = "com.example",
            totalForegroundTimeMs = 60_000L,
            firstTimestampMs = 1_000L,
            lastTimestampMs = 2_000L,
            lastTimeUsedMs = 1_500L,
            launchCount = 5L,
        )
        val decoded = KitUsageInfo.fromList(original.toList())
        assertEquals(original, decoded)
    }

    @Test
    fun `KitUsageInfo nullable timestamp fields survive null round-trip`() {
        val original = KitUsageInfo(
            packageName = "com.example",
            totalForegroundTimeMs = 0L,
            launchCount = 0L,
        )
        val decoded = KitUsageInfo.fromList(original.toList())
        assertNull(decoded.firstTimestampMs)
        assertNull(decoded.lastTimestampMs)
        assertNull(decoded.lastTimeUsedMs)
    }

    @Test
    fun `KitUsageInfo preserves zero foreground time`() {
        val original = KitUsageInfo(packageName = "com.example", totalForegroundTimeMs = 0L, launchCount = 0L)
        val decoded = KitUsageInfo.fromList(original.toList())
        assertEquals(0L, decoded.totalForegroundTimeMs)
        assertEquals(0L, decoded.launchCount)
    }

    // KitUsageEvent --------------------------------------------------------------

    @Test
    fun `KitUsageEvent toList and fromList round-trip with className`() {
        val original = KitUsageEvent(
            packageName = "com.example",
            type = "foreground",
            timestampMs = 1_000L,
            className = "com.example.MainActivity",
        )
        val decoded = KitUsageEvent.fromList(original.toList())
        assertEquals(original, decoded)
    }

    @Test
    fun `KitUsageEvent null className survives round-trip`() {
        val original = KitUsageEvent(
            packageName = "com.example",
            type = "background",
            timestampMs = 2_000L,
        )
        val decoded = KitUsageEvent.fromList(original.toList())
        assertNull(decoded.className)
        assertEquals("background", decoded.type)
    }

    @Test
    fun `KitUsageEvent preserves all type strings`() {
        val types = listOf("foreground", "background", "screenInteractive", "screenNonInteractive",
            "keyguardShown", "keyguardHidden", "unknown")
        types.forEach { type ->
            val e = KitUsageEvent(packageName = "pkg", type = type, timestampMs = 0L)
            assertEquals(type, KitUsageEvent.fromList(e.toList()).type)
        }
    }

    // KitAppInfo -----------------------------------------------------------------

    @Test
    fun `KitAppInfo toList and fromList round-trip without icon`() {
        val original = KitAppInfo(
            packageName = "com.example",
            appName = "Example App",
            isSystemApp = false,
            versionName = "1.0.0",
        )
        val decoded = KitAppInfo.fromList(original.toList())
        assertEquals(original.packageName, decoded.packageName)
        assertEquals(original.appName, decoded.appName)
        assertEquals(original.isSystemApp, decoded.isSystemApp)
        assertEquals(original.versionName, decoded.versionName)
        assertNull(decoded.iconPng)
    }

    @Test
    fun `KitAppInfo null optional fields survive round-trip`() {
        val original = KitAppInfo(
            packageName = "com.example",
            appName = "Example",
            isSystemApp = true,
        )
        val decoded = KitAppInfo.fromList(original.toList())
        assertNull(decoded.iconPng)
        assertNull(decoded.versionName)
        assertEquals(true, decoded.isSystemApp)
    }

    @Test
    fun `KitAppInfo isSystemApp false survives round-trip`() {
        val original = KitAppInfo(packageName = "com.example", appName = "App", isSystemApp = false)
        val decoded = KitAppInfo.fromList(original.toList())
        assertEquals(false, decoded.isSystemApp)
    }
}
