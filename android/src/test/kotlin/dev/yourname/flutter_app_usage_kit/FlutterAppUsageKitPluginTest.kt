package dev.yourname.flutter_app_usage_kit

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import kotlin.test.Test
import kotlin.test.assertNotNull
import kotlin.test.assertSame

internal class FlutterAppUsageKitPluginTest {

    @Test
    fun `plugin can be instantiated`() {
        assertNotNull(FlutterAppUsageKitPlugin())
    }

    @Test
    fun `plugin is its own AppUsageKitHostApi`() {
        val plugin = FlutterAppUsageKitPlugin()
        // Cast verifies the structural conformance at runtime.
        val api: AppUsageKitHostApi = plugin
        assertSame(plugin, api)
    }

    @Test
    fun `plugin is its own FlutterPlugin`() {
        val plugin = FlutterAppUsageKitPlugin()
        val fp: FlutterPlugin = plugin
        assertSame(plugin, fp)
    }

    @Test
    fun `plugin is its own ActivityAware`() {
        val plugin = FlutterAppUsageKitPlugin()
        val aa: ActivityAware = plugin
        assertSame(plugin, aa)
    }
}
