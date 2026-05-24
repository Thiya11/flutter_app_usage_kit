package dev.yourname.flutter_app_usage_kit

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import java.io.ByteArrayOutputStream

internal class AppInfoHandler(private val context: Context) {

    private val pm: PackageManager get() = context.packageManager

    fun getAppInfo(packageName: String, includeIcon: Boolean): KitAppInfo? {
        return try {
            val appInfo = getApplicationInfo(packageName)
            buildKitAppInfo(appInfo, includeIcon)
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    fun getInstalledApps(includeIcons: Boolean, includeSystemApps: Boolean): List<KitAppInfo> {
        val apps = getInstalledApplications()
        return apps
            .filter { includeSystemApps || !it.isSystemApp }
            .mapNotNull { appInfo ->
                try {
                    buildKitAppInfo(appInfo, includeIcons)
                } catch (_: Exception) {
                    null
                }
            }
    }

    private fun getApplicationInfo(packageName: String): ApplicationInfo =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getApplicationInfo(packageName, PackageManager.ApplicationInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.getApplicationInfo(packageName, 0)
        }

    private fun getInstalledApplications(): List<ApplicationInfo> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getInstalledApplications(PackageManager.ApplicationInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.getInstalledApplications(0)
        }

    private fun buildKitAppInfo(appInfo: ApplicationInfo, includeIcon: Boolean): KitAppInfo {
        val appName = pm.getApplicationLabel(appInfo).toString()
        val versionName = runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                pm.getPackageInfo(appInfo.packageName, PackageManager.PackageInfoFlags.of(0L)).versionName
            } else {
                @Suppress("DEPRECATION")
                pm.getPackageInfo(appInfo.packageName, 0).versionName
            }
        }.getOrNull()
        val icon = if (includeIcon) {
            runCatching { drawableToPng(pm.getApplicationIcon(appInfo)) }.getOrNull()
        } else {
            null
        }
        return KitAppInfo(
            packageName = appInfo.packageName,
            appName = appName,
            isSystemApp = appInfo.isSystemApp,
            iconPng = icon,
            versionName = versionName,
        )
    }

    private val ApplicationInfo.isSystemApp: Boolean
        get() = (flags and ApplicationInfo.FLAG_SYSTEM) != 0

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            drawable.bitmap
        } else {
            val w = drawable.intrinsicWidth.coerceAtLeast(1)
            val h = drawable.intrinsicHeight.coerceAtLeast(1)
            val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        return ByteArrayOutputStream().also { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        }.toByteArray()
    }
}
