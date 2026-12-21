package pro.momin.localmind

import android.content.Intent
import androidx.test.platform.app.InstrumentationRegistry
import java.util.concurrent.FutureTask

// Launch in the target process. ActivityScenario's separate EmptyActivity
// cannot load the test runner classes on the API 37 test device.
class MainActivityTestHost : AutoCloseable {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val activity = instrumentation.startActivitySync(
        Intent(instrumentation.targetContext, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    ) as MainActivity

    fun onActivity(block: (MainActivity) -> Unit) {
        // Propagate assertions to JUnit instead of crashing the app's main thread.
        val action = FutureTask { block(activity) }
        instrumentation.runOnMainSync(action)
        action.get()
    }

    override fun close() {
        onActivity { it.finish() }
        instrumentation.waitForIdleSync()
    }
}
