package ketch.core.state

import fs.atomic
import fs.joinPath
import ketch.core.error.KetchError
import ketch.core.report.Report
import ketch.core.testing.withTempDir
import kotlinx.io.files.Path
import kotlin.test.Test
import kotlin.test.assertFailsWith

class LockUnixTest {
    @Test
    fun aLockHeldByAnotherUsersProcessIsNotStolen(): Unit =
        withTempDir { dir ->
            val path = joinPath(dir, "lock")
            // pid 1 is running and is not ours to signal. `kill(pid, 0)` fails with EPERM there; that
            // must still count as alive, or a waiter would steal a lock held by another user.
            atomic(path, "1".encodeToByteArray())
            assertFailsWith<KetchError.Busy> { Lock.acquirePath(path, Report.silent()) }
        }
}
