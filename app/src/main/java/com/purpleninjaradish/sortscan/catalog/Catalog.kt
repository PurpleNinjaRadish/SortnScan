package com.purpleninjaradish.sortscan.catalog

class CatalogCard(
    val scryfallId: String,
    val name: String,
    val setCode: String,
    val setName: String,
    val collectorNumber: String,
    val rarity: String,
    val finishes: List<String>,
    val oracleId: String,
)

class CatalogMatch(
    val index: Int,
    val score: Float,
    val card: CatalogCard,
    val upsideDown: Boolean,
)

/** In-memory catalog of L2-normalised 128-d embeddings with brute-force cosine search. */
class Catalog(
    val version: Int,
    val sourceUpdatedAt: String,
    val cards: Array<CatalogCard>,
    private val embeddings: FloatArray,
) {
    val rows: Int get() = cards.size

    /**
     * Top matches for one query. The ~115,000 rows are split across the phone's cores and each part keeps its own
     * short list; the lists are merged at the end. Same results as one pass, several times faster.
     */
    fun search(query: FloatArray, topK: Int, upsideDown: Boolean): List<CatalogMatch> {
        val parts = PARTS.coerceAtMost(maxOf(1, rows / MIN_ROWS_PER_PART))
        val bestIndex = IntArray(topK * parts) { -1 }
        val bestScore = FloatArray(topK * parts) { -Float.MAX_VALUE }
        if (parts == 1) scanRows(query, 0, rows, topK, bestIndex, bestScore, 0)
        else {
            val per = (rows + parts - 1) / parts
            val jobs = (0 until parts).map { p ->
                POOL.submit { scanRows(query, p * per, minOf(rows, (p + 1) * per), topK, bestIndex, bestScore, p * topK) }
            }
            jobs.forEach { it.get() }
        }
        val order = (bestScore.indices).filter { bestIndex[it] >= 0 }.sortedByDescending { bestScore[it] }
        val seenIds = HashSet<String>()
        val matches = ArrayList<CatalogMatch>(topK)
        for (i in order) {
            val card = cards[bestIndex[i]]
            if (!seenIds.add(card.scryfallId)) continue
            matches.add(CatalogMatch(bestIndex[i], bestScore[i], card, upsideDown))
            if (matches.size == topK) break
        }
        return matches
    }

    /** Brute-force cosine scores for rows [from, to), keeping the best topK in index/score at slot [base, base+topK). */
    private fun scanRows(query: FloatArray, from: Int, to: Int, topK: Int, index: IntArray, score: FloatArray, base: Int) {
        val last = base + topK - 1
        var offset = from * DIMENSIONS
        for (row in from until to) {
            var dot = 0f
            var d = 0
            while (d < DIMENSIONS) {   // unrolled by 4: fewer loop checks in the hot loop
                dot += query[d] * embeddings[offset + d] + query[d + 1] * embeddings[offset + d + 1] +
                    query[d + 2] * embeddings[offset + d + 2] + query[d + 3] * embeddings[offset + d + 3]
                d += 4
            }
            offset += DIMENSIONS
            if (dot <= score[last]) continue
            var slot = last
            while (slot > base && score[slot - 1] < dot) {
                score[slot] = score[slot - 1]
                index[slot] = index[slot - 1]
                slot--
            }
            score[slot] = dot
            index[slot] = row
        }
    }

    companion object {
        const val DIMENSIONS = 128
        private const val MIN_ROWS_PER_PART = 8_000
        private val PARTS = Runtime.getRuntime().availableProcessors().coerceIn(1, 4)
        private val POOL: java.util.concurrent.ExecutorService = java.util.concurrent.Executors.newFixedThreadPool(PARTS) { r ->
            Thread(r, "catalog-search").apply { isDaemon = true }
        }
    }
}
