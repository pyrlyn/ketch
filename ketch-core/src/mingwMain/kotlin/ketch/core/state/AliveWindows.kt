@file:OptIn(ExperimentalForeignApi::class)

package ketch.core.state

import kotlinx.cinterop.ExperimentalForeignApi
import kotlinx.cinterop.alloc
import kotlinx.cinterop.memScoped
import kotlinx.cinterop.ptr
import kotlinx.cinterop.value
import platform.windows.CloseHandle
import platform.windows.DWORDVar
import platform.windows.GetExitCodeProcess
import platform.windows.GetLastError
import platform.windows.OpenProcess

/**
 * [OpenProcess] rather than `tasklist`. Spawning `tasklist` on every contended acquire is slow enough
 * that the listing can miss a live pid under load, and that reads as gone — stealing a lock still
 * held. `ERROR_ACCESS_DENIED` means the process exists but is not ours to open, so it is alive; that
 * is the same rule `tasklist` was kept for. Anything else that is not "no such process" is treated
 * as held: never steal on doubt.
 */
actual fun processAlive(pid: Long): Boolean {
    if (pid < 0L || pid > UInt.MAX_VALUE.toLong()) return false
    val handle = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, pid.toUInt())
    val alive =
        if (handle == null) {
            // Capture immediately: later Win32 calls overwrite it.
            GetLastError().toInt() != ERROR_INVALID_PARAMETER
        } else {
            try {
                memScoped {
                    val code = alloc<DWORDVar>()
                    GetExitCodeProcess(handle, code.ptr) == 0 || code.value.toInt() == STILL_ACTIVE
                }
            } finally {
                CloseHandle(handle)
            }
        }
    return alive
}

/** `PROCESS_QUERY_LIMITED_INFORMATION`: enough for [GetExitCodeProcess] without a full query right. */
private const val PROCESS_QUERY_LIMITED_INFORMATION: UInt = 0x1000u

/** `GetExitCodeProcess` reports this while the process has not exited. */
private const val STILL_ACTIVE = 259

/** Win32 `ERROR_INVALID_PARAMETER`: [OpenProcess] when that pid is not running. */
private const val ERROR_INVALID_PARAMETER = 87
