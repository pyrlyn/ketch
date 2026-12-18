package ketch.e2e

import fs.TempDir
import ketch.e2e.support.ketchBare
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class ArgumentsWindowsTest {
    @Test
    fun historyPreservesUnicodeInOneQuotedArgument() {
        TempDir.create("ketch-argv").use { temp ->
            val name = "tool \u6F22 \uD83D\uDE42"
            val out = ketchBare("--root", temp.path.toString(), "history", name, envs = mapOf("NO_COLOR" to "1"))
            assertTrue(out.success, "$out")
            assertEquals("no history recorded for $name\n", out.stdout)
            assertEquals("", out.stderr)
        }
    }
}
