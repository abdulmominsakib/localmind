package pro.momin.localmind

import android.app.ActivityManager
import android.content.ComponentName
import android.media.browse.MediaBrowser
import com.ryanheise.audioservice.AudioService
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AudioStartupTest {
    @Suppress("DEPRECATION") // Only inspecting our own services.
    @Test fun rendersBeforeMediaBindingAndAcceptsALaterConnection() {
        MainActivityTestHost().use { scenario ->
            val rendered = CountDownLatch(1)
            scenario.onActivity { activity ->
                val renderer = checkNotNull(activity.provideFlutterEngine(activity)).renderer
                renderer.addIsDisplayingFlutterUiListener(object : FlutterUiDisplayListener {
                    override fun onFlutterUiDisplayed() {
                        renderer.removeIsDisplayingFlutterUiListener(this)
                        rendered.countDown()
                    }

                    override fun onFlutterUiNoLongerDisplayed() {}
                })
            }
            assertTrue("Flutter startup stalled", rendered.await(30, TimeUnit.SECONDS))

            val connected = CountDownLatch(1)
            lateinit var browser: MediaBrowser
            scenario.onActivity { activity ->
                val service = ComponentName(activity, AudioService::class.java)
                val manager = activity.getSystemService(ActivityManager::class.java)
                assertFalse(manager.getRunningServices(Int.MAX_VALUE).any { it.service == service })
                browser = MediaBrowser(activity, service, object : MediaBrowser.ConnectionCallback() {
                    override fun onConnected() {
                        connected.countDown()
                    }
                }, null)
                browser.connect()
            }
            try {
                assertTrue("Media service unavailable", connected.await(10, TimeUnit.SECONDS))
            } finally {
                scenario.onActivity { browser.disconnect() }
            }
        }
    }
}
