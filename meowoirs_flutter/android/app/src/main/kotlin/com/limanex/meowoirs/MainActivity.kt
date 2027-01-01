package com.limanex.meowoirs

import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID

class MainActivity : FlutterActivity() {
    companion object {
        private const val COLLAGE_SHARE_CHANNEL = "com.limanex.meowoirs/collage_share"
        private const val SHARE_CACHE_SUBDIR = "meowoirs_collage_share"
        private const val SHARE_CACHE_MAX_AGE_MS = 15L * 60L * 1000L
    }

    private fun isWithinCanonicalDirectory(candidate: File, directory: File): Boolean {
        val root = directory.canonicalPath
        val target = candidate.canonicalPath
        val prefix = if (root.endsWith(File.separator)) root else "$root${File.separator}"
        return target.startsWith(prefix)
    }

    private fun isAllowedShareSource(sourceFile: File): Boolean {
        val flutterDocsCollages = File(File(applicationInfo.dataDir, "app_flutter"), "collages")
        val allowedDirs = listOf(
            cacheDir,
            File(filesDir, "collages"),
            flutterDocsCollages,
        )
        return allowedDirs.any { dir -> isWithinCanonicalDirectory(sourceFile, dir) }
    }

    private fun pruneStaleShareCacheFiles(
        shareCacheDir: File,
        currentTimeMs: Long = System.currentTimeMillis(),
    ) {
        val children = shareCacheDir.listFiles() ?: return
        val cutoffMs = currentTimeMs - SHARE_CACHE_MAX_AGE_MS
        for (child in children) {
            if (
                child.isFile &&
                child.name.startsWith("collage_share_") &&
                child.lastModified() < cutoffMs
            ) {
                runCatching { child.delete() }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            COLLAGE_SHARE_CHANNEL,
        ).setMethodCallHandler { call, result ->
            if (call.method != "sharePngFile") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val filePath = call.argument<String>("filePath")?.trim().orEmpty()
            val subject = call.argument<String>("subject")
            val text = call.argument<String>("text")

            if (filePath.isEmpty()) {
                result.error("FILE_MISSING", "Collage PNG path is empty.", null)
                return@setMethodCallHandler
            }

            try {
                val sourceFile = File(filePath)
                if (!sourceFile.exists() || sourceFile.length() <= 0L) {
                    result.error("FILE_MISSING", "Collage PNG file could not be found.", null)
                    return@setMethodCallHandler
                }

                if (!isAllowedShareSource(sourceFile)) {
                    result.error(
                        "INVALID_PATH",
                        "Collage PNG file is outside permitted app directories.",
                        null,
                    )
                    return@setMethodCallHandler
                }

                val shareCacheDir = File(cacheDir, SHARE_CACHE_SUBDIR)
                if (!shareCacheDir.exists()) {
                    shareCacheDir.mkdirs()
                }
                pruneStaleShareCacheFiles(shareCacheDir)

                val shareFile = if (isWithinCanonicalDirectory(sourceFile, shareCacheDir)) {
                    sourceFile
                } else {
                    val stagedName = "collage_share_${UUID.randomUUID()}.png"
                    val staged = File(shareCacheDir, stagedName)
                    sourceFile.copyTo(staged, overwrite = true)
                    staged
                }

                val authority = "${applicationContext.packageName}.collage_share_provider"
                val contentUri = FileProvider.getUriForFile(this, authority, shareFile)

                val sendIntent = Intent(Intent.ACTION_SEND).apply {
                    type = "image/png"
                    putExtra(Intent.EXTRA_STREAM, contentUri)
                    if (!subject.isNullOrBlank()) {
                        putExtra(Intent.EXTRA_SUBJECT, subject)
                    }
                    if (!text.isNullOrBlank()) {
                        putExtra(Intent.EXTRA_TEXT, text)
                    }
                    clipData = ClipData.newRawUri("Meowoirs Collage", contentUri)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }

                if (sendIntent.resolveActivity(packageManager) == null) {
                    result.success("unavailable")
                    return@setMethodCallHandler
                }

                val chooserTitle = subject?.takeIf { it.isNotBlank() } ?: "Meowoirs Collage"
                val chooser = Intent.createChooser(sendIntent, chooserTitle).apply {
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                startActivity(chooser)
                result.success("shared")
            } catch (_: ActivityNotFoundException) {
                result.success("unavailable")
            } catch (e: Exception) {
                result.error(
                    "SHARE_FAILED",
                    e.localizedMessage ?: "Unable to open Android share sheet.",
                    null,
                )
            }
        }
    }
}
