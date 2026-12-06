package dev.sagron.zerotrustprivacy

import java.net.InetAddress
import java.util.concurrent.Callable
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * The test of the DNS guide: asks the phone's own DNS (Private DNS when it
 * is on) for a few names that tracker-blocking services refuse, and for one
 * every service answers. Only the names are looked up; nothing is fetched
 * from them.
 */
object DnsTest {
    private const val WAIT_SECONDS = 8L

    fun resolve(hosts: List<String>): List<Map<String, Any?>> {
        val pool = Executors.newFixedThreadPool(hosts.size.coerceIn(1, 8))
        try {
            val jobs = hosts.map { host ->
                host to pool.submit(Callable { lookUp(host) })
            }
            return jobs.map { (host, job) ->
                try {
                    job.get(WAIT_SECONDS, TimeUnit.SECONDS)
                } catch (e: Exception) {
                    mapOf("host" to host, "addresses" to emptyList<String>(), "error" to "timeout")
                }
            }
        } finally {
            pool.shutdownNow()
        }
    }

    private fun lookUp(host: String): Map<String, Any?> = try {
        val addresses = InetAddress.getAllByName(host).map { address ->
            address.hostAddress
        }
        mapOf("host" to host, "addresses" to addresses, "error" to null)
    } catch (e: Exception) {
        // UnknownHostException: the service said there is no such name.
        mapOf("host" to host, "addresses" to emptyList<String>(), "error" to "noAnswer")
    }
}
