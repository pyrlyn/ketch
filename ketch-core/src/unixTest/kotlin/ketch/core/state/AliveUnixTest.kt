package ketch.core.state

import platform.posix.getpid
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class AliveUnixTest {
    @Test
    fun thisProcessIsAlive() {
        assertTrue(processAlive(getpid().toLong()))
    }

    @Test
    fun aPidAboveTheUsualProcessIdRangeIsGone() {
        // The stale-lock sentinel in LockTest: a waiter must reclaim, not treat it as held.
        assertFalse(processAlive(999_999L), "pid 999999 must not look live")
    }

    @Test
    fun pidOneIsAliveEvenWhenWeCannotSignalIt() {
        // launchd / init: the case `kill(pid, 0)` fails with EPERM. That must still read as held.
        assertTrue(processAlive(1L))
    }

    @Test
    fun aPidOutsideTheUnixProcessIdRangeIsGone() {
        assertFalse(processAlive(-1L))
        assertFalse(processAlive(Int.MAX_VALUE.toLong() + 1L))
    }
}
