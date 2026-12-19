package pro.momin.localmind

import org.junit.Assert.*
import org.junit.Test

class ForegroundHoldsTest {
    private val holds = ForegroundHolds()
    private val events = mutableListOf<String>()
    private fun start(type: String) = holds.acquire(type, { events.add("start") }, { events.add("refresh") })
    private fun stop(type: String) = holds.release(type, { events.add("stop") }, { events.add("refresh") })

    @Test fun stopDuringStartAndImmediateRestartShareOneDeadline() {
        start("chat")
        stop("chat")
        start("mic")
        assertTrue(holds.pending)
        assertEquals(listOf("start"), events)
        holds.started()
        start("api")
        stop("mic")
        stop("api")
        assertEquals(listOf("start", "refresh", "refresh", "stop"), events)
    }

    @Test fun destructionDoesNotWipeAQueuedReplacement() {
        start("chat")
        holds.started()
        stop("chat")
        start("api")
        holds.destroyed()
        assertTrue("api" in holds)
        assertTrue(holds.pending)
        holds.started()
        holds.destroyed()
        assertFalse(holds.held)
    }

    @Test fun rejectedStartOrRefreshDoesNotLeakHolds() {
        assertThrows(SecurityException::class.java) {
            holds.acquire("mic", { throw SecurityException() }, { true })
        }
        assertFalse(holds.held)
        assertFalse(holds.pending)
        start("chat")
        holds.started()
        assertThrows(IllegalStateException::class.java) {
            holds.acquire("api", { fail() }, { false })
        }
        assertTrue("chat" in holds)
        assertFalse("api" in holds)
    }
}
