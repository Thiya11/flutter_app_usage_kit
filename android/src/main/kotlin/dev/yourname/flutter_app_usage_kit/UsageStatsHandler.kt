package dev.yourname.flutter_app_usage_kit

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build

internal class UsageStatsHandler(private val context: Context) {

    private val manager: UsageStatsManager
        get() = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

    fun queryUsageStats(startMs: Long, endMs: Long, interval: String): List<KitUsageInfo> {
        val intervalType = intervalNameToType(interval)
        val stats = manager.queryUsageStats(intervalType, startMs, endMs) ?: return emptyList()
        return stats.map { stat ->
            KitUsageInfo(
                packageName = stat.packageName,
                totalForegroundTimeMs = stat.totalTimeInForeground,
                firstTimestampMs = stat.firstTimeStamp.takeIf { it > 0L },
                lastTimestampMs = stat.lastTimeStamp.takeIf { it > 0L },
                lastTimeUsedMs = stat.lastTimeUsed.takeIf { it > 0L },
                launchCount = getLaunchCountCompat(stat),
            )
        }
    }

    fun queryEvents(
        startMs: Long,
        endMs: Long,
        packageFilter: List<String?>?,
    ): List<KitUsageEvent> {
        val events = manager.queryEvents(startMs, endMs) ?: return emptyList()
        val filterSet = packageFilter?.filterNotNull()?.toSet()
        val result = mutableListOf<KitUsageEvent>()
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (filterSet != null && event.packageName !in filterSet) continue
            result += KitUsageEvent(
                packageName = event.packageName,
                type = eventTypeToName(event.eventType),
                timestampMs = event.timeStamp,
                className = event.className?.takeIf { it.isNotEmpty() },
            )
        }
        return result
    }

    // getAppLaunchCount() is @hide — access via reflection; return 0 if unavailable.
    private fun getLaunchCountCompat(stat: android.app.usage.UsageStats): Long {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return 0L
        return try {
            val method = stat.javaClass.getMethod("getAppLaunchCount")
            (method.invoke(stat) as? Int)?.toLong() ?: 0L
        } catch (_: Exception) {
            0L
        }
    }

    internal fun intervalNameToType(name: String): Int = when (name) {
        "daily"   -> UsageStatsManager.INTERVAL_DAILY
        "weekly"  -> UsageStatsManager.INTERVAL_WEEKLY
        "monthly" -> UsageStatsManager.INTERVAL_MONTHLY
        "yearly"  -> UsageStatsManager.INTERVAL_YEARLY
        else      -> UsageStatsManager.INTERVAL_BEST
    }

    // Use integer literals to avoid compile-time API-level constraints on constants
    // that share the same values across renamed API versions.
    internal fun eventTypeToName(eventType: Int): String = when (eventType) {
        1    -> "foreground"           // MOVE_TO_FOREGROUND (API 21) / ACTIVITY_RESUMED (API 29)
        2    -> "background"           // MOVE_TO_BACKGROUND (API 21) / ACTIVITY_PAUSED  (API 29)
        15   -> "screenInteractive"    // SCREEN_INTERACTIVE    (API 23)
        16   -> "screenNonInteractive" // SCREEN_NON_INTERACTIVE (API 23)
        17   -> "keyguardShown"        // KEYGUARD_SHOWN        (API 23)
        18   -> "keyguardHidden"       // KEYGUARD_HIDDEN       (API 23)
        else -> "unknown"
    }
}
