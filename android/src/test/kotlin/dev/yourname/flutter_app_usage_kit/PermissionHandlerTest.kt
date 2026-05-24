package dev.yourname.flutter_app_usage_kit

import android.app.AppOpsManager
import android.content.Context
import org.mockito.ArgumentMatchers.anyInt
import org.mockito.ArgumentMatchers.anyString
import org.mockito.kotlin.mock
import org.mockito.kotlin.whenever
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

// PermissionHandler is tested with a mocked Context + mocked AppOpsManager.
// isReturnDefaultValues=true in build.gradle.kts ensures Process.myUid()
// returns 0 instead of throwing RuntimeException("Stub!").
internal class PermissionHandlerTest {

    private val appOps = mock<AppOpsManager>()
    private val context = mock<Context>().also {
        whenever(it.getSystemService(Context.APP_OPS_SERVICE)).thenReturn(appOps)
        whenever(it.packageName).thenReturn("com.test.app")
    }

    private val handler = PermissionHandler(context)

    @Test
    fun `hasPermission returns true when AppOpsManager grants MODE_ALLOWED`() {
        // MODE_ALLOWED = 0
        whenever(appOps.checkOpNoThrow(anyString(), anyInt(), anyString()))
            .thenReturn(AppOpsManager.MODE_ALLOWED)
        assertTrue(handler.hasPermission())
    }

    @Test
    fun `hasPermission returns false when AppOpsManager returns MODE_IGNORED`() {
        // MODE_IGNORED = 1
        whenever(appOps.checkOpNoThrow(anyString(), anyInt(), anyString()))
            .thenReturn(AppOpsManager.MODE_IGNORED)
        assertFalse(handler.hasPermission())
    }

    @Test
    fun `hasPermission returns false when AppOpsManager returns MODE_ERRORED`() {
        // MODE_ERRORED = 2
        whenever(appOps.checkOpNoThrow(anyString(), anyInt(), anyString()))
            .thenReturn(AppOpsManager.MODE_ERRORED)
        assertFalse(handler.hasPermission())
    }

    @Test
    fun `hasPermission returns false when AppOpsManager returns MODE_DEFAULT`() {
        // MODE_DEFAULT = 3
        whenever(appOps.checkOpNoThrow(anyString(), anyInt(), anyString()))
            .thenReturn(AppOpsManager.MODE_DEFAULT)
        assertFalse(handler.hasPermission())
    }
}
