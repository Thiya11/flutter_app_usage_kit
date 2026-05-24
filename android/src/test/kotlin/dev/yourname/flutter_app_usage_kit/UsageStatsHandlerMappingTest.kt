package dev.yourname.flutter_app_usage_kit

import android.content.Context
import org.mockito.kotlin.mock
import kotlin.test.Test
import kotlin.test.assertEquals

// Tests the pure mapping logic in UsageStatsHandler without needing a real
// Android runtime. Both functions are internal so they're visible here.
internal class UsageStatsHandlerMappingTest {

    // Passing a mock context is enough — the mapping functions never call it.
    private val handler = UsageStatsHandler(mock<Context>())

    // eventTypeToName ------------------------------------------------------------

    @Test fun `maps 1 to foreground`() = assertEquals("foreground", handler.eventTypeToName(1))
    @Test fun `maps 2 to background`() = assertEquals("background", handler.eventTypeToName(2))
    @Test fun `maps 15 to screenInteractive`() = assertEquals("screenInteractive", handler.eventTypeToName(15))
    @Test fun `maps 16 to screenNonInteractive`() = assertEquals("screenNonInteractive", handler.eventTypeToName(16))
    @Test fun `maps 17 to keyguardShown`() = assertEquals("keyguardShown", handler.eventTypeToName(17))
    @Test fun `maps 18 to keyguardHidden`() = assertEquals("keyguardHidden", handler.eventTypeToName(18))
    @Test fun `maps unknown int to unknown`() = assertEquals("unknown", handler.eventTypeToName(99))
    @Test fun `maps 0 to unknown`() = assertEquals("unknown", handler.eventTypeToName(0))

    // intervalNameToType ---------------------------------------------------------
    // UsageStatsManager constants: DAILY=0, WEEKLY=1, MONTHLY=2, YEARLY=3, BEST=4

    @Test fun `maps daily to 0`() = assertEquals(0, handler.intervalNameToType("daily"))
    @Test fun `maps weekly to 1`() = assertEquals(1, handler.intervalNameToType("weekly"))
    @Test fun `maps monthly to 2`() = assertEquals(2, handler.intervalNameToType("monthly"))
    @Test fun `maps yearly to 3`() = assertEquals(3, handler.intervalNameToType("yearly"))
    @Test fun `maps bestFit to 4`() = assertEquals(4, handler.intervalNameToType("bestFit"))
    @Test fun `maps unknown name to INTERVAL_BEST (4)`() = assertEquals(4, handler.intervalNameToType("invalid"))
    @Test fun `maps empty string to INTERVAL_BEST (4)`() = assertEquals(4, handler.intervalNameToType(""))
}
