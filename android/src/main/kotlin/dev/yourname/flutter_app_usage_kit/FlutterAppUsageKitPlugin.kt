package dev.yourname.flutter_app_usage_kit

import android.app.Activity
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** Flutter plugin that exposes Android's UsageStatsManager to Dart via Pigeon. */
class FlutterAppUsageKitPlugin : FlutterPlugin, ActivityAware, AppUsageKitHostApi {

    private lateinit var permissionHandler: PermissionHandler
    private lateinit var usageStatsHandler: UsageStatsHandler
    private lateinit var appInfoHandler: AppInfoHandler

    // SupervisorJob so one failing coroutine doesn't cancel the scope.
    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())

    private var activity: Activity? = null

    // -------------------------------------------------------------------------
    // FlutterPlugin
    // -------------------------------------------------------------------------

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        val ctx = binding.applicationContext
        permissionHandler = PermissionHandler(ctx)
        usageStatsHandler = UsageStatsHandler(ctx)
        appInfoHandler = AppInfoHandler(ctx)
        AppUsageKitHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        AppUsageKitHostApi.setUp(binding.binaryMessenger, null)
        scope.cancel()
    }

    // -------------------------------------------------------------------------
    // ActivityAware
    // -------------------------------------------------------------------------

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    // -------------------------------------------------------------------------
    // AppUsageKitHostApi — each method dispatches I/O work off the main thread
    // -------------------------------------------------------------------------

    override fun hasPermission(callback: (Result<Boolean>) -> Unit) {
        scope.launch(Dispatchers.IO) {
            callback(runCatching { permissionHandler.hasPermission() })
        }
    }

    override fun openPermissionSettings(callback: (Result<Unit>) -> Unit) {
        // Must run on main thread to start an Activity.
        scope.launch(Dispatchers.Main) {
            callback(runCatching { permissionHandler.openPermissionSettings(activity) })
        }
    }

    override fun isSupported(callback: (Result<Boolean>) -> Unit) {
        callback(Result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP))
    }

    override fun queryUsageStats(
        startMs: Long,
        endMs: Long,
        interval: String,
        callback: (Result<List<KitUsageInfo>>) -> Unit,
    ) {
        scope.launch(Dispatchers.IO) {
            callback(runCatching { usageStatsHandler.queryUsageStats(startMs, endMs, interval) })
        }
    }

    override fun queryEvents(
        startMs: Long,
        endMs: Long,
        packageFilter: List<String?>?,
        callback: (Result<List<KitUsageEvent>>) -> Unit,
    ) {
        scope.launch(Dispatchers.IO) {
            callback(runCatching { usageStatsHandler.queryEvents(startMs, endMs, packageFilter) })
        }
    }

    override fun getAppInfo(
        packageName: String,
        includeIcon: Boolean,
        callback: (Result<KitAppInfo?>) -> Unit,
    ) {
        scope.launch(Dispatchers.IO) {
            callback(runCatching { appInfoHandler.getAppInfo(packageName, includeIcon) })
        }
    }

    override fun getInstalledApps(
        includeIcons: Boolean,
        includeSystemApps: Boolean,
        callback: (Result<List<KitAppInfo>>) -> Unit,
    ) {
        scope.launch(Dispatchers.IO) {
            callback(runCatching { appInfoHandler.getInstalledApps(includeIcons, includeSystemApps) })
        }
    }
}
