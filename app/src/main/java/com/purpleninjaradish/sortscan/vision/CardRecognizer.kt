package com.purpleninjaradish.sortscan.vision

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import android.content.Context
import java.nio.FloatBuffer

class Detection(
    val cornersPx: FloatArray,
    val sharpness: Float,
) {
    val cardPresent: Boolean get() = sharpness >= MIN_SHARPNESS

    companion object {
        const val MIN_SHARPNESS = 0.02f
    }
}

/**
 * Runs CollectorVision's Cornelius corner detector and Milo embedder on the phone, fully offline.
 *
 * Speed: tries the fastest setup first and checks it. XNNPACK (ONNX Runtime's engine tuned for ARM phones) with
 * graph optimizations, then plain CPU with optimizations, then the original unoptimized setup. A faster setup is
 * only kept if, on a fixed test image, it gives the same corners and practically the same card embedding as the
 * unoptimized one, so recognition results don't change. [engine] says which one is in use.
 */
class CardRecognizer(context: Context) : AutoCloseable {
    private val environment = OrtEnvironment.getEnvironment()
    private val detector: OrtSession
    private val embedder: OrtSession
    var engine: String = "CPU (unoptimized)"
        private set

    init {
        val detectorModel = readAsset(context, "cornelius.onnx")
        val embedderModel = readAsset(context, "milo.onnx")
        val reference = OrtSession.SessionOptions().apply {
            setIntraOpNumThreads(4)
            setOptimizationLevel(OrtSession.SessionOptions.OptLevel.NO_OPT)
        }
        var chosen: Pair<OrtSession, OrtSession>? = null
        val candidates = listOf<Pair<String, () -> OrtSession.SessionOptions>>(
            "XNNPACK" to {
                OrtSession.SessionOptions().apply {
                    setIntraOpNumThreads(1)   // XNNPACK runs its own thread pool
                    setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
                    addXnnpack(mapOf("intra_op_num_threads" to "4"))
                }
            },
            "CPU (optimized)" to {
                OrtSession.SessionOptions().apply {
                    setIntraOpNumThreads(4)
                    setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
                }
            },
        )
        val refDetector = environment.createSession(detectorModel, reference)
        val refEmbedder = environment.createSession(embedderModel, reference)
        val expected = selfTest(refDetector, refEmbedder)
        for ((name, make) in candidates) {
            val pair = runCatching {
                val options = make()
                environment.createSession(detectorModel, options) to environment.createSession(embedderModel, options)
            }.getOrNull() ?: continue
            val got = runCatching { selfTest(pair.first, pair.second) }.getOrNull()
            if (got != null && sameResult(expected, got)) { chosen = pair; engine = name; break }
            pair.first.close(); pair.second.close()
        }
        if (chosen != null) {
            refDetector.close(); refEmbedder.close()
            detector = chosen.first; embedder = chosen.second
        } else {
            detector = refDetector; embedder = refEmbedder
        }
    }

    /** Corners and embedding for a fixed synthetic "card on a table" image. */
    private fun selfTest(det: OrtSession, emb: OrtSession): Pair<FloatArray, FloatArray> {
        val dSize = ImageMath.DETECTOR_SIZE
        val dIn = FloatArray(3 * dSize * dSize) { i ->
            val p = i % (dSize * dSize); val x = p % dSize; val y = p / dSize
            if (x in dSize / 4..dSize * 3 / 4 && y in dSize / 6..dSize * 5 / 6) ((x * 7 + y * 3 + i / (dSize * dSize) * 50) % 255) / 255f else 0.2f
        }
        val corners = OnnxTensor.createTensor(environment, FloatBuffer.wrap(dIn), longArrayOf(1, 3, dSize.toLong(), dSize.toLong())).use { t ->
            det.run(mapOf("image" to t)).use { r -> val b = (r.get(0) as OnnxTensor).floatBuffer; FloatArray(8) { b.get(it) } }
        }
        val cSize = ImageMath.CROP_SIZE
        val cIn = FloatArray(3 * cSize * cSize) { i -> val p = i % (cSize * cSize); (((p % cSize) * 5 + (p / cSize) * 11 + i / (cSize * cSize) * 40) % 255) / 255f }
        val embedding = OnnxTensor.createTensor(environment, FloatBuffer.wrap(cIn), longArrayOf(1, 3, cSize.toLong(), cSize.toLong())).use { t ->
            emb.run(mapOf("image" to t)).use { r -> val b = (r.get(0) as OnnxTensor).floatBuffer; ImageMath.l2Normalise(FloatArray(b.remaining()) { b.get(it) }) }
        }
        return corners to embedding
    }

    private fun sameResult(a: Pair<FloatArray, FloatArray>, b: Pair<FloatArray, FloatArray>): Boolean {
        val cornersClose = a.first.indices.all { kotlin.math.abs(a.first[it] - b.first[it]) < 0.01f }
        if (a.second.size != b.second.size) return false
        var cos = 0f
        for (i in a.second.indices) cos += a.second[i] * b.second[i]
        return cornersClose && cos > 0.999f
    }

    fun detect(pixels: IntArray, width: Int, height: Int): Detection {
        val size = ImageMath.DETECTOR_SIZE
        val input = ImageMath.resizeToTensor(pixels, width, height, size)
        OnnxTensor.createTensor(environment, FloatBuffer.wrap(input), longArrayOf(1, 3, size.toLong(), size.toLong())).use { tensor ->
            detector.run(mapOf("image" to tensor)).use { result ->
                val cornersBuffer = (result.get(0) as OnnxTensor).floatBuffer
                val corners = FloatArray(8) { cornersBuffer.get(it) }
                val sharpness = (result.get(2) as OnnxTensor).floatBuffer.get(0)
                return Detection(ImageMath.orderCorners(corners, width, height), sharpness)
            }
        }
    }

    fun crop(pixels: IntArray, width: Int, height: Int, detection: Detection): IntArray =
        ImageMath.warp(pixels, width, height, detection.cornersPx, ImageMath.CROP_SIZE)

    fun embed(crop: IntArray, rotate180: Boolean): FloatArray {
        val size = ImageMath.CROP_SIZE
        val input = ImageMath.cropToTensor(crop, size, rotate180)
        OnnxTensor.createTensor(environment, FloatBuffer.wrap(input), longArrayOf(1, 3, size.toLong(), size.toLong())).use { tensor ->
            embedder.run(mapOf("image" to tensor)).use { result ->
                val buffer = (result.get(0) as OnnxTensor).floatBuffer
                val embedding = FloatArray(buffer.remaining()) { buffer.get(it) }
                return ImageMath.l2Normalise(embedding)
            }
        }
    }

    override fun close() {
        detector.close()
        embedder.close()
    }

    private fun readAsset(context: Context, name: String): ByteArray =
        context.assets.open(name).use { it.readBytes() }
}
