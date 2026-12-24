package ketch.core.state

import platform.posix.ESRCH
import platform.posix.errno
import platform.posix.kill

/**
 * [kill] with signal 0 rather than `ps`. Spawning `ps` on every contended acquire is slow enough
 * that the listing can miss a live pid under load, and that reads as gone — stealing a lock still
 * held. `EPERM` means the process exists but is not ours to signal, so it is alive; a naive
 * `kill(pid, 0)` that treated any failure as gone would steal a lock held by another user.
 * `ESRCH` is the only "not running" answer. Anything else is treated as held: never steal on doubt.
 */
actual fun processAlive(pid: Long): Boolean {
    if (pid <= 0L || pid > Int.MAX_VALUE.toLong()) return false
    val rc = kill(pid.toInt(), 0)
    return rc == 0 || errno != ESRCH
}
