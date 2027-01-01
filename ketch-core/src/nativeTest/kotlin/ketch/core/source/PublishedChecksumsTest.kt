package ketch.core.source

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class PublishedChecksumsTest {
    private val one = "a".repeat(64)
    private val two = "b".repeat(64)
    private val said = mutableListOf<String>()
    private val published = PublishedChecksums("tool.tar.gz", said::add)

    @Test
    fun filesThatDisagreeAboutTheWantedAssetAreNamedAndTheFirstHashStays() {
        published.addFile("tool.tar.gz.sha256", one)
        published.addFile("SHA256SUMS", "$two  tool.tar.gz\n$two  other.zip\n")
        assertEquals(one, published.toMap()["tool.tar.gz"])
        val message = said.single()
        for (name in listOf("tool.tar.gz", "SHA256SUMS", "tool.tar.gz.sha256")) assertTrue(name in message, message)
    }

    @Test
    fun aFileThatDisagreesWithTheReleasesDigestIsNamed() {
        published.add("tool.tar.gz", one, "GitHub's own digest")
        published.addFile("checksums.txt", "$two  tool.tar.gz\n")
        assertEquals(mapOf("tool.tar.gz" to one), published.toMap())
        assertTrue("checksums.txt disagrees with GitHub's own digest" in said.single(), said.toString())
    }

    @Test
    fun filesThatAgreeOrDisagreeAboutAnotherAssetSayNothing() {
        published.addFile("tool.tar.gz.sha256", one.uppercase())
        published.addFile("SHA256SUMS", "$one  tool.tar.gz\n$one  other.zip\n")
        published.addFile("other.zip.sha256", two)
        assertEquals(mapOf("tool.tar.gz" to one, "other.zip" to one), published.toMap())
        assertEquals(emptyList(), said)
        assertFalse("missing" in published)
    }
}
