package pro.momin.localmind

import android.app.ActivityManager
import android.os.SystemClock
import androidx.test.core.app.ActivityScenario
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertTrue
import org.junit.Test

class ChatForegroundServiceTest {
    @Suppress("DEPRECATION") // Apps can still inspect their own services.
    private fun awaitService(running: Boolean) {
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val manager = context.getSystemService(ActivityManager::class.java)
        val deadline = SystemClock.elapsedRealtime() + 10000
        do {
            val service = manager.getRunningServices(Int.MAX_VALUE).firstOrNull {
                it.service.className == ChatForegroundService::class.java.name
            }
            if (if (running) service?.foreground == true else service == null) return
            SystemClock.sleep(100)
        } while (SystemClock.elapsedRealtime() < deadline)
        throw AssertionError("Expected chat foreground service running=$running")
    }

    @Test fun rapidStopsAndRestartsLeaveOnlyTheFinalHold() {
        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            try {
                repeat(3) {
                    scenario.onActivity { activity ->
                        ChatForegroundService.startService(activity)
                        ChatForegroundService.stopService(activity, ChatForegroundService.TYPE_SPECIAL_USE)
                        ChatForegroundService.startService(activity)
                    }
                    awaitService(true)
                    scenario.onActivity { activity ->
                        assertTrue(ChatForegroundService.isHeld)
                        ChatForegroundService.stopService(activity, ChatForegroundService.TYPE_SPECIAL_USE)
                    }
                    awaitService(false)
                }
            } finally {
                scenario.onActivity { activity ->
                    ChatForegroundService.stopService(activity, ChatForegroundService.TYPE_SPECIAL_USE)
                }
            }
        }
    }
}
