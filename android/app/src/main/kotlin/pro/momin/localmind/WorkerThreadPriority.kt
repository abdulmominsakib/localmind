package pro.momin.localmind

import android.os.Process
import java.io.File
import java.io.IOException

/**
 * Puts Dart worker threads that run at background priority back to the
 * default priority.
 *
 * A Linux thread starts with the priority and scheduling group of the thread
 * that created it. Dart creates its worker threads from whichever thread
 * needed one, so a worker made from a background thread runs in the
 * background group (slow cores, long timer slack). llama.cpp creates its
 * compute threads from the worker that runs the GGUF engine, so all of them
 * inherit that, and GGUF generation stays slow until the app restarts (#157).
 */
object WorkerThreadPriority {
    private const val DART_WORKER_PREFIX = "DartWorker"

    /** Returns how many threads were moved back to the default priority. */
    fun restore(): Int {
        val tasks = File("/proc/self/task").listFiles() ?: return 0
        var restored = 0
        for (task in tasks) {
            val tid = task.name.toIntOrNull() ?: continue
            val name = try {
                File(task, "comm").readText().trim()
            } catch (_: IOException) {
                continue // The thread exited.
            }
            if (!name.startsWith(DART_WORKER_PREFIX)) continue
            try {
                if (Process.getThreadPriority(tid) > Process.THREAD_PRIORITY_DEFAULT) {
                    // Also moves the thread out of the background group.
                    Process.setThreadPriority(tid, Process.THREAD_PRIORITY_DEFAULT)
                    restored++
                }
            } catch (_: IllegalArgumentException) {
                // The thread exited.
            } catch (_: SecurityException) {
                // Not allowed on this device; leave it as it is.
            }
        }
        return restored
    }
}
