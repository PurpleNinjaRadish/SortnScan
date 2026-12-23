package com.purpleninjaradish.sortscan

import android.media.AudioManager
import android.media.ToneGenerator

/**
 * Short sounds while scanning: one chime when a card is added to the list (and, when sorting, before the next
 * card is fed), and a lower double tone when a card couldn't be recognized and goes to the review bin.
 * Uses the system tone generator, so there are no sound files to ship.
 */
class Chime : AutoCloseable {
    private val tones = runCatching { ToneGenerator(AudioManager.STREAM_MUSIC, 85) }.getOrNull()

    fun added() { runCatching { tones?.startTone(ToneGenerator.TONE_PROP_BEEP, 140) } }

    fun unsure() { runCatching { tones?.startTone(ToneGenerator.TONE_PROP_NACK, 260) } }

    override fun close() { runCatching { tones?.release() } }
}
