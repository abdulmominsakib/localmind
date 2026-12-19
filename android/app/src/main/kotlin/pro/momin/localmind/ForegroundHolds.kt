package pro.momin.localmind

/** Main-thread state shared by the service and Flutter channel handlers. */
internal class ForegroundHolds {
    private val types = mutableSetOf<String>()
    var pending = false
        private set
    val held get() = types.isNotEmpty()
    operator fun contains(type: String) = type in types

    fun acquire(type: String, start: () -> Unit, refresh: () -> Boolean) {
        if (type in types) return
        if (!pending && !held) {
            // Start once. A second start creates a second Android deadline
            // even when onStartCommand has not yet delivered the first one.
            start()
            pending = true
        }
        types.add(type)
        if (!pending && !refresh()) {
            types.remove(type)
            throw IllegalStateException("Foreground promotion refused")
        }
    }

    fun started() {
        pending = false
    }

    fun release(type: String, stop: () -> Unit, refresh: () -> Unit) {
        if (!types.remove(type) || pending) return
        if (held) refresh() else stop()
    }

    fun destroyed() {
        // An old instance may finish stopping after a new start was sent.
        if (!pending) types.clear()
    }
}
