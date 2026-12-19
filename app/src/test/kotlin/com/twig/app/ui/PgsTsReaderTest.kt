package com.twig.app.ui

import androidx.media3.common.util.ParsableByteArray
import androidx.media3.extractor.DiscardingTrackOutput
import androidx.media3.extractor.ExtractorOutput
import androidx.media3.extractor.ForwardingTrackOutput
import androidx.media3.extractor.SeekMap
import androidx.media3.extractor.TrackOutput
import androidx.media3.extractor.ts.TsPayloadReader
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
@androidx.annotation.OptIn(androidx.media3.common.util.UnstableApi::class)
class PgsTsReaderTest {
    @Test fun flushesIncompleteDisplaySetOnlyAtEndOfInput() {
        val emitted = mutableListOf<Int>()
        val track = object : ForwardingTrackOutput(DiscardingTrackOutput()) {
            override fun sampleMetadata(timeUs: Long, flags: Int, size: Int, offset: Int, cryptoData: TrackOutput.CryptoData?) {
                emitted += size
            }
        }
        val reader = PgsTsReader(null)
        reader.createTracks(object : ExtractorOutput {
            override fun track(id: Int, type: Int): TrackOutput = track
            override fun seekMap(seekMap: SeekMap) = Unit
            override fun endTracks() = Unit
        }, TsPayloadReader.TrackIdGenerator(1, 1))
        reader.packetStarted(1000L, 0)
        reader.consume(ParsableByteArray(byteArrayOf(0x14, 0, 1, 1)))
        reader.packetFinished()
        assertEquals(emptyList<Int>(), emitted)
        reader.endOfInputReached()
        reader.endOfInputReached()
        assertEquals(listOf(4), emitted)
    }
}
