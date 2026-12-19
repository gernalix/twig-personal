package androidx.media3.decoder.ffmpeg;

import static org.junit.Assert.*;

import androidx.media3.common.Format;
import androidx.media3.common.MimeTypes;
import androidx.media3.decoder.DecoderInputBuffer;
import androidx.media3.decoder.SimpleDecoderOutputBuffer;
import androidx.test.ext.junit.runners.AndroidJUnit4;
import androidx.test.platform.app.InstrumentationRegistry;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.ByteBuffer;
import org.junit.Test;
import org.junit.runner.RunWith;

@RunWith(AndroidJUnit4.class)
public final class DecoderSmokeTest {
    @Test public void decodesSyntheticAc3FrameThroughNativeFfmpeg() throws Exception {
        assertTrue("JNI library must load", FfmpegLibrary.isAvailable());
        assertTrue(FfmpegLibrary.supportsFormat(MimeTypes.AUDIO_AC3));
        assertTrue(FfmpegLibrary.supportsFormat(MimeTypes.AUDIO_E_AC3));
        assertTrue(FfmpegLibrary.supportsFormat(MimeTypes.AUDIO_DTS));
        assertTrue(FfmpegLibrary.supportsFormat(MimeTypes.AUDIO_TRUEHD));
        byte[] frame;
        try (InputStream input = InstrumentationRegistry.getInstrumentation()
                .getContext().getAssets().open("tone.ac3")) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[1024];
            for (int n; (n = input.read(buffer)) != -1; ) out.write(buffer, 0, n);
            frame = out.toByteArray();
        }
        Format format = new Format.Builder().setSampleMimeType(MimeTypes.AUDIO_AC3)
                .setChannelCount(2).setSampleRate(48000).build();
        FfmpegAudioDecoder decoder = new FfmpegAudioDecoder(format, 2, 2, 4096, false);
        try {
            DecoderInputBuffer input = decoder.dequeueInputBuffer();
            assertNotNull(input);
            input.ensureSpaceForWrite(frame.length);
            input.data.put(frame);
            input.flip();
            decoder.queueInputBuffer(input);
            SimpleDecoderOutputBuffer output = null;
            long deadline = System.nanoTime() + 5_000_000_000L;
            while (output == null && System.nanoTime() < deadline) {
                output = decoder.dequeueOutputBuffer();
                if (output == null) Thread.sleep(10);
            }
            assertNotNull("FFmpeg must emit decoded PCM", output);
            try {
                assertEquals(2, decoder.getChannelCount());
                assertEquals(48000, decoder.getSampleRate());
                ByteBuffer pcm = output.data;
                assertNotNull(pcm);
                assertTrue(pcm.remaining() > 0);
                boolean nonZero = false;
                while (pcm.hasRemaining()) nonZero |= pcm.get() != 0;
                assertTrue("Synthetic sine wave must not decode to silence", nonZero);
            } finally {
                output.release();
            }
        } finally {
            decoder.release();
        }
    }
}
