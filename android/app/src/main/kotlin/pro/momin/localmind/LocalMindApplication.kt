package pro.momin.localmind

import android.app.Application
import android.util.Log
import androidx.work.Configuration
import com.ryanheise.audioservice.AudioServicePlugin

class LocalMindApplication : Application(), Configuration.Provider {
    override fun onCreate() {
        super.onCreate()
        // Native callbacks and TTS belong to the process, not an Activity or
        // media Service. Android still reclaims the entire idle process.
        AudioServicePlugin.setRetainFlutterEngine(true)
    }

    // WorkManager (used by background downloads and the home widget) writes
    // to its own SQLite database while scheduling work. On a full disk that
    // throws SQLiteFullException on a WorkManager thread, which crashed the
    // app. Log it instead: the work is simply not scheduled until there is
    // room again.
    override val workManagerConfiguration: Configuration
        get() = Configuration.Builder()
            .setInitializationExceptionHandler { error ->
                Log.e(TAG, "WorkManager could not initialize", error)
            }
            .setSchedulingExceptionHandler { error ->
                Log.e(TAG, "WorkManager could not schedule work", error)
            }
            .build()

    private companion object {
        const val TAG = "LocalMindApplication"
    }
}
