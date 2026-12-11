package com.mlmvpn.core.warp

/**
 * Adapts AndroidLibXrayLite v26.10.31, whose CoreController exposes
 * queryAllOutboundTrafficStats() instead of the former per-key queryStats().
 * Each sampling cycle drains all native counters once; values stay cached per
 * (tag, direction) until their matching legacy lookup consumes them.
 */
internal class StatsCompat(private val readAll: () -> String) {
    private val pending = mutableMapOf<Pair<String, String>, Long>()

    @Synchronized
    fun beginSamplingCycle() {
        parse(readAll()).forEach { (key, value) ->
            pending[key] = Math.addExact(pending[key] ?: 0L, value)
        }
    }

    @Synchronized
    fun queryStats(tag: String, direction: String): Long =
        pending.remove(tag to direction) ?: 0L

    private fun parse(snapshot: String): Map<Pair<String, String>, Long> {
        val counters = mutableMapOf<Pair<String, String>, Long>()
        for (record in snapshot.split(';')) {
            if (record.isEmpty()) continue
            val fields = record.split(',', limit = 3)
            require(fields.size == 3 && fields[0].isNotEmpty() && fields[1].isNotEmpty()) {
                "Malformed Xray traffic stats record"
            }
            val value = fields[2].toLongOrNull()
                ?: error("Invalid byte count in Xray traffic stats")
            require(value >= 0) { "Negative byte count in Xray traffic stats" }
            val key = fields[0] to fields[1]
            counters[key] = Math.addExact(counters[key] ?: 0L, value)
        }
        return counters
    }
}
