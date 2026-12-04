package com.purpleninjaradish.sortscan.update

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import com.purpleninjaradish.sortscan.catalog.CatalogStore
import org.json.JSONArray
import java.io.File
import java.net.HttpURLConnection
import java.net.URL

class AppRelease(
    val versionName: String,
    val apkUrl: String,
    val apkSize: Long,
    val pageUrl: String,
)

/** Finds newer SortnScan builds in the GitHub repo's releases and installs them. */
object AppUpdater {
    private const val RELEASES_URL = "https://api.github.com/repos/PurpleNinjaRadish/SortnScan/releases?per_page=20"
    private val TAG = Regex("^sortnscan-v(\\d+)\\.(\\d+)\\.(\\d+)$")

    fun currentVersion(context: Context): String =
        runCatching { context.packageManager.getPackageInfo(context.packageName, 0).versionName }.getOrNull() ?: "0.0.0"

    fun findNewer(currentVersion: String): AppRelease? {
        val connection = URL(RELEASES_URL).openConnection() as HttpURLConnection
        try {
            connection.connectTimeout = 15_000
            connection.readTimeout = 30_000
            connection.setRequestProperty("User-Agent", CatalogStore.USER_AGENT)
            connection.setRequestProperty("Accept", "application/vnd.github+json")
            if (connection.responseCode !in 200..299) throw IllegalStateException("GitHub answered HTTP ${connection.responseCode}")
            val releases = JSONArray(connection.inputStream.bufferedReader().use { it.readText() })
            var best: AppRelease? = null
            var bestVersion = parse(currentVersion) ?: listOf(0, 0, 0)
            for (i in 0 until releases.length()) {
                val release = releases.getJSONObject(i)
                if (release.optBoolean("draft")) continue
                val match = TAG.matchEntire(release.optString("tag_name")) ?: continue
                val version = match.groupValues.drop(1).map { it.toInt() }
                if (compare(version, bestVersion) <= 0) continue
                val assets = release.optJSONArray("assets") ?: continue
                for (a in 0 until assets.length()) {
                    val asset = assets.getJSONObject(a)
                    if (!asset.optString("name").endsWith(".apk")) continue
                    best = AppRelease(
                        versionName = version.joinToString("."),
                        apkUrl = asset.getString("browser_download_url"),
                        apkSize = asset.optLong("size"),
                        pageUrl = release.optString("html_url"),
                    )
                    bestVersion = version
                    break
                }
            }
            return best
        } finally {
            connection.disconnect()
        }
    }

    fun download(context: Context, release: AppRelease, onProgress: (Float) -> Unit): File {
        val directory = File(context.cacheDir, "updates").apply { mkdirs() }
        directory.listFiles()?.forEach { it.delete() }
        val target = File(directory, "SortnScan-${release.versionName}.apk")
        var url = release.apkUrl
        var connection: HttpURLConnection
        var redirects = 0
        while (true) {
            connection = URL(url).openConnection() as HttpURLConnection
            connection.instanceFollowRedirects = false
            connection.connectTimeout = 20_000
            connection.readTimeout = 60_000
            connection.setRequestProperty("User-Agent", CatalogStore.USER_AGENT)
            val code = connection.responseCode
            if (code in 300..399 && redirects < 5) {
                url = connection.getHeaderField("Location") ?: throw IllegalStateException("Download redirect had no address.")
                connection.disconnect()
                redirects++
                continue
            }
            if (code !in 200..299) {
                connection.disconnect()
                throw IllegalStateException("Download failed: HTTP $code")
            }
            break
        }
        try {
            val total = if (release.apkSize > 0) release.apkSize else connection.contentLengthLong
            var done = 0L
            connection.inputStream.use { input ->
                target.outputStream().buffered().use { output ->
                    val buffer = ByteArray(64 * 1024)
                    while (true) {
                        val read = input.read(buffer)
                        if (read < 0) break
                        output.write(buffer, 0, read)
                        done += read
                        if (total > 0) onProgress(done.toFloat() / total)
                    }
                }
            }
            if (release.apkSize > 0 && target.length() != release.apkSize) {
                target.delete()
                throw IllegalStateException("The download was incomplete. Try again.")
            }
            return target
        } finally {
            connection.disconnect()
        }
    }

    fun canInstall(context: Context): Boolean =
        Build.VERSION.SDK_INT < 26 || context.packageManager.canRequestPackageInstalls()

    fun openInstallPermission(context: Context) {
        val intent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${context.packageName}"))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    fun install(context: Context, apk: File) {
        val uri = FileProvider.getUriForFile(context, "${context.packageName}.files", apk)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    private fun parse(version: String): List<Int>? {
        val parts = version.split('.').mapNotNull { it.toIntOrNull() }
        return if (parts.size >= 3) parts.take(3) else null
    }

    private fun compare(a: List<Int>, b: List<Int>): Int {
        for (i in 0 until 3) {
            val diff = a[i].compareTo(b[i])
            if (diff != 0) return diff
        }
        return 0
    }
}
