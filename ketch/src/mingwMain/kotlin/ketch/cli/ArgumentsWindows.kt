@file:OptIn(ExperimentalForeignApi::class)

package ketch.cli

import kotlinx.cinterop.ExperimentalForeignApi
import kotlinx.cinterop.IntVar
import kotlinx.cinterop.alloc
import kotlinx.cinterop.get
import kotlinx.cinterop.memScoped
import kotlinx.cinterop.ptr
import kotlinx.cinterop.toKString
import kotlinx.cinterop.value
import platform.windows.CommandLineToArgvW
import platform.windows.GetCommandLineW
import platform.windows.LocalFree

// Kotlin/Native's narrow argv can already have lost characters before main runs on Windows.
// Get the wide, already quoted command line and let Windows split it into UTF-16 arguments.
internal actual fun platformArguments(args: Array<String>): List<String> =
    memScoped {
        val commandLine = GetCommandLineW() ?: return@memScoped args.toList()
        val count = alloc<IntVar>()
        val wideArgs = CommandLineToArgvW(commandLine, count.ptr) ?: return@memScoped args.toList()
        try {
            // Element zero is the executable path, just as in the narrow OS argv.
            List((count.value - 1).coerceAtLeast(0)) { index ->
                wideArgs[index + 1]?.toKString() ?: return@memScoped args.toList()
            }
        } finally {
            LocalFree(wideArgs)
        }
    }
