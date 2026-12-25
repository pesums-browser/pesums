package com.pesums.browser

import android.os.SystemClock
import android.content.ContentValues
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.Bitmap
import androidx.appcompat.app.AppCompatDelegate
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.os.StatFs
import android.provider.MediaStore
import android.provider.Settings
import android.util.Base64
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.IntentFilter
import androidx.core.os.LocaleListCompat

class MainActivity : FlutterActivity() {

    private val STORAGE_CHANNEL = "com.pesums.browser/storage"
    private val DOWNLOADS_CHANNEL = "com.pesums.browser/download_service"
    private val DOWNLOADS_EVENTS_CHANNEL = "com.pesums.browser/download_events"
    private val SHORTCUT_CHANNEL = "shortcut_channel"
    private val WEBSITE_URL_KEY = "website_url"
    private val TAG = "MainActivity"

    private val coroutineScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private val mainHandler = Handler(Looper.getMainLooper())

    private var pendingShortcutUrl: String? = null
    private var inBackground = false
    private var lastMedia: Intent? = null
    private var lastMediaAt = 0L
    // ── native downloader event plumbing ───────────────────────────────────
    private var downloadEventSink: EventChannel.EventSink? = null
    private var isDownloadReceiverRegistered = false

    private val downloadStatusReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            intent ?: return
            val map = mapOf(
                "taskId" to intent.getStringExtra("taskId"),
                "state" to intent.getStringExtra("state"),
                "bytesWritten" to intent.getLongExtra("bytesWritten", 0L),
                "totalBytes" to intent.getLongExtra("totalBytes", -1L),
                "percent" to intent.getIntExtra("percent", 0),
                "error" to intent.getStringExtra("error"),
                "finalUri" to intent.getStringExtra("finalUri"),
            )
            mainHandler.post {
                downloadEventSink?.success(map)
            }
        }
    }

    private fun safeRegisterDownloadReceiver() {
        if (isDownloadReceiverRegistered) return
        val filter = IntentFilter("com.pesums.browser.DOWNLOAD_STATUS")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(downloadStatusReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(downloadStatusReceiver, filter)
        }
        isDownloadReceiverRegistered = true
    }

    private fun safeUnregisterDownloadReceiver() {
        if (!isDownloadReceiverRegistered) return
        try {
            unregisterReceiver(downloadStatusReceiver)
        } catch (e: IllegalArgumentException) {
            Log.w(TAG, "downloadStatusReceiver was already unregistered", e)
        }
        isDownloadReceiverRegistered = false
    }

 override fun onCreate(savedInstanceState: Bundle?) {
    AppCompatDelegate.setApplicationLocales(LocaleListCompat.forLanguageTags("en-US"))
    // AppCompatDelegate.setDefaultNightMode(AppCompatDelegate.MODE_NIGHT_NO)
    super.onCreate(savedInstanceState)
applyPesumsTheme()
    // Capture BOTH shortcut extra and real VIEW-intent data (http/https link taps)
    pendingShortcutUrl = intent.getStringExtra(WEBSITE_URL_KEY) ?: intent.dataString
    forwardTapToServiceIfNeeded(intent)

    // if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
    //     val prefs: SharedPreferences = getSharedPreferences("pesums_prefs", MODE_PRIVATE)
    //     if (!prefs.getBoolean("battery_opt_asked", false)) {
    //         prefs.edit().putBoolean("battery_opt_asked", true).apply()
    //         try {
    //             startActivity(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
    //                 data = Uri.parse("package:$packageName")
    //             })
    //         } catch (e: Exception) {
    //             Log.e(TAG, "Battery optimization intent failed", e)
    //         }
    //     }
    // }
}

override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    forwardTapToServiceIfNeeded(intent)

    val url = intent.getStringExtra(WEBSITE_URL_KEY) ?: intent.dataString
    if (url != null) {
        pendingShortcutUrl = url
        try {
            shortcutMethodChannel?.invokeMethod("onShortcutTapped", url)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to send URL to Flutter on new intent", e)
        }
    }
}

    private var shortcutMethodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
setupThemeChannel(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DOWNLOADS_CHANNEL
        ).setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<*, *>
            val taskId = args?.get("taskId") as? String

            val i = Intent(this, DownloadForegroundService::class.java)

            when (call.method) {
                "start" -> {
                    val url = args?.get("url") as? String
                    val filePath = args?.get("filePath") as? String
                    val mimeType = args?.get("mimeType") as? String ?: "application/octet-stream"
                    if (taskId == null || url == null || filePath == null) {
                        result.error("MISSING_ARGS", "taskId/url/filePath required for start", null)
                        return@setMethodCallHandler
                    }
                    i.action = DownloadForegroundService.ACTION_START
                    i.putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
                    i.putExtra(DownloadForegroundService.EXTRA_URL, url)
                    i.putExtra(DownloadForegroundService.EXTRA_FILE_PATH, filePath)
                    i.putExtra(DownloadForegroundService.EXTRA_MIME_TYPE, mimeType)
                    startForegroundServiceCompat(i)
                    result.success(null)
                }

                "saveBytes" -> {
                    val bytes = args?.get("bytes") as? ByteArray
                    val fileName = args?.get("fileName") as? String
                    val mimeType = args?.get("mimeType") as? String ?: "application/octet-stream"

                    if (bytes == null || fileName == null) {
                        result.error("INVALID_ARGS", "bytes and fileName are required", null)
                        return@setMethodCallHandler
                    }

                    val tempFile = java.io.File(cacheDir, "blob_tmp_${System.currentTimeMillis()}")
                    try {
                        tempFile.writeBytes(bytes)
                        val finalUri = publishBlobToMediaStore(tempFile, fileName, mimeType)
                        if (finalUri != null) {
                            result.success(finalUri)
                        } else {
                            result.error("PUBLISH_FAILED", "Could not publish to MediaStore", null)
                        }
                    } catch (e: Exception) {
                        result.error("WRITE_FAILED", e.message, null)
                    } finally {
                        tempFile.delete()
                    }
                }

                "pause" -> {
                    if (taskId == null) { result.error("MISSING_ARGS", "taskId required", null); return@setMethodCallHandler }
                    i.action = DownloadForegroundService.ACTION_PAUSE
                    i.putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
                    startServiceSafely(i)
                    result.success(null)
                }

                "dismiss" -> {
                    if (taskId == null) { result.error("MISSING_ARGS", "taskId required", null); return@setMethodCallHandler }
                    i.action = DownloadForegroundService.ACTION_DISMISS
                    i.putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
                    startServiceSafely(i)
                    result.success(null)
                }

                "resume" -> {
                    if (taskId == null) { result.error("MISSING_ARGS", "taskId required", null); return@setMethodCallHandler }
                    i.action = DownloadForegroundService.ACTION_RESUME
                    i.putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
                    startServiceSafely(i)
                    result.success(null)
                }

                "cancel" -> {
                    if (taskId == null) { result.error("MISSING_ARGS", "taskId required", null); return@setMethodCallHandler }
                    i.action = DownloadForegroundService.ACTION_CANCEL
                    i.putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
                    startServiceSafely(i)
                    result.success(null)
                }

                "stopAll" -> {
                    i.action = DownloadForegroundService.ACTION_STOP
                    startServiceSafely(i)
                    result.success(null)
                }

                "stop" -> {
                    i.action = DownloadForegroundService.ACTION_STOP
                    startServiceSafely(i)
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, DOWNLOADS_EVENTS_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                    downloadEventSink = sink
                    safeRegisterDownloadReceiver()
                }

                override fun onCancel(arguments: Any?) {
                    downloadEventSink = null
                    safeUnregisterDownloadReceiver()
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.pesums.browser/mime")
            .setMethodCallHandler { call, result ->
                if (call.method == "getMimeType") {
                    val ext = (call.arguments as? Map<*, *>)?.get("extension") as? String
                    val mime = ext?.let {
                        android.webkit.MimeTypeMap.getSingleton().getMimeTypeFromExtension(it.lowercase())
                    }
                    result.success(mime)
                } else {
                    result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStorageInfo" -> mainHandler.post {
                        result.success(mapOf(
                            "totalSpace" to getTotalInternalStorageSize(),
                            "freeSpace" to getFreeInternalStorageSize()
                        ))
                    }
                    else -> mainHandler.post { result.notImplemented() }
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "android_app_retain")
            .setMethodCallHandler { call, result ->
                if (call.method == "sendToBackground") {
                    moveTaskToBack(true)
                    result.success(null)
                }
            }

        // ── media notification controls ──
               // ── media notification controls ──
        val mediaCh = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.pesums.browser/media")
        MediaPlaybackService.commandSink = { cmd, pos ->
            mainHandler.post {
                try { mediaCh.invokeMethod("onCommand", mapOf("cmd" to cmd, "pos" to pos)) }
                catch (e: Exception) { Log.w(TAG, "media command failed", e) }
            }
        }
        mediaCh.setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    val a = call.arguments as? Map<*, *>
                    val i = Intent(this, MediaPlaybackService::class.java).apply {
                        action = MediaPlaybackService.ACTION_UPDATE
                        putExtra("state", a?.get("state") as? String ?: "paused")
                        putExtra("title", a?.get("title") as? String ?: "")
                        putExtra("artist", a?.get("artist") as? String ?: "")
                        putExtra("pos", (a?.get("pos") as? Number)?.toLong() ?: 0L)
                        putExtra("dur", (a?.get("dur") as? Number)?.toLong() ?: -1L)
                        putExtra("rate", (a?.get("rate") as? Number)?.toFloat() ?: 1f)
                        putExtra("next", a?.get("next") as? Boolean ?: false)
                        putExtra("prev", a?.get("prev") as? Boolean ?: false)
                        putExtra("art", a?.get("art") as? String ?: "")
                    }
                    lastMedia = i
                    lastMediaAt = SystemClock.elapsedRealtime()
                    if (inBackground) pushMedia(i)   // in the foreground we only remember it
                    result.success(null)
                }
                "stop" -> {
                    lastMedia = null
                    if (MediaPlaybackService.running) {
                        startServiceSafely(Intent(this, MediaPlaybackService::class.java).apply {
                            action = MediaPlaybackService.ACTION_STOP
                        })
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        val shortcutChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHORTCUT_CHANNEL)
        shortcutMethodChannel = shortcutChannel

        shortcutChannel.setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<String, Any>
            when (call.method) {
                "createLegacyShortcut", "createDynamicShortcut" -> {
                    val title = args?.get("title") as? String
                    val iconBase64 = args?.get("iconBase64") as? String
                    val url = args?.get("url") as? String
                    if (title != null && url != null) {
                        try {
                            createPinnedShortcut(title, iconBase64, url)
                            mainHandler.post { result.success("Shortcut created for $title") }
                        } catch (e: Exception) {
                            Log.e(TAG, "Shortcut creation failed", e)
                            mainHandler.post {
                                result.error("SHORTCUT_ERROR", "Failed to create shortcut", e.message)
                            }
                        }
                    } else {
                        mainHandler.post {
                            result.error("MISSING_ARGS", "Title or URL missing", null)
                        }
                    }
                }
              "getShortcutUrl" -> mainHandler.post {
    val url = pendingShortcutUrl
    pendingShortcutUrl = null
    intent.removeExtra(WEBSITE_URL_KEY)
    intent.data = null
    result.success(url)
}
                else -> mainHandler.post { result.notImplemented() }
            }
        }

        // pendingShortcutUrl?.let { url ->
        //     try {
        //         shortcutChannel.invokeMethod("onShortcutTapped", url)
        //     } catch (e: Exception) {
        //         Log.e(TAG, "Failed to send shortcut URL to Flutter", e)
        //     }
        //     pendingShortcutUrl = null
        // }
    }









    // ── theme: Flutter decides, Kotlin follows ──
    private var themeMode = "system" // system | light | dark | amoled

    // listens for Flutter's choice
    private fun setupThemeChannel(engine: FlutterEngine) {
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.pesums.browser/theme")
            .setMethodCallHandler { call, result ->
                if (call.method != "setTheme") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                themeMode = call.argument<String>("mode") ?: "system"
                // Android 12+: tell the system this app's own dark/light choice
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val night = when (themeMode) {
                        "light" -> android.app.UiModeManager.MODE_NIGHT_NO
                        "dark", "amoled" -> android.app.UiModeManager.MODE_NIGHT_YES
                        else -> android.app.UiModeManager.MODE_NIGHT_AUTO // follow phone
                    }
                    getSystemService(android.app.UiModeManager::class.java)
                        .setApplicationNightMode(night)
                }
                applyPesumsTheme()
                result.success(null)
            }
    }

    // applies the choice to the native window and WebView
    private fun applyPesumsTheme() {
        val phoneDark = (resources.configuration.uiMode and
            android.content.res.Configuration.UI_MODE_NIGHT_MASK) ==
            android.content.res.Configuration.UI_MODE_NIGHT_YES
        val dark = when (themeMode) {
            "light" -> false
            "dark", "amoled" -> true
            else -> phoneDark
        }
        theme.applyStyle(if (dark) R.style.PesumsDark else R.style.PesumsLight, true)
        val bg = when {
            !dark -> android.graphics.Color.WHITE
            themeMode == "amoled" -> android.graphics.Color.BLACK
            else -> android.graphics.Color.rgb(18, 18, 18)
        }
        window.setBackgroundDrawable(android.graphics.drawable.ColorDrawable(bg))
        Log.d(TAG, "theme=$themeMode dark=$dark")
    }

    // runs when the phone switches light/dark
    override fun onConfigurationChanged(newConfig: android.content.res.Configuration) {
        super.onConfigurationChanged(newConfig)
        applyPesumsTheme()
    }






    private fun pushMedia(i: Intent) {
        val playing = i.getStringExtra("state") == "playing"
        try {
            if (MediaPlaybackService.running) startService(i)
            else if (playing) startForegroundServiceCompat(i)
        } catch (e: Exception) {
            Log.w(TAG, "media update dropped", e)
        }
    }

    // app left the screen: show the media notification if something is playing
    override fun onStop() {
        super.onStop()
        inBackground = true
        val m = lastMedia ?: return
        if (m.getStringExtra("state") != "playing") return
        val i = Intent(m)
        if (m.getLongExtra("dur", -1L) > 0) {
            val passed = ((SystemClock.elapsedRealtime() - lastMediaAt) * m.getFloatExtra("rate", 1f)).toLong()
            i.putExtra("pos", m.getLongExtra("pos", 0L) + passed)
        }
        pushMedia(i)
    }

    // app is back on screen: remove the notification
    override fun onStart() {
        super.onStart()
        inBackground = false
        if (MediaPlaybackService.running) {
            startServiceSafely(Intent(this, MediaPlaybackService::class.java).apply {
                action = MediaPlaybackService.ACTION_STOP
            })
        }
    }
    private fun startForegroundServiceCompat(intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun startServiceSafely(intent: Intent) {
        try {
            startService(intent)
        } catch (e: IllegalStateException) {
            Log.w(TAG, "startServiceSafely: service unavailable, action dropped: ${intent.action}", e)
        }
    }

    private fun forwardTapToServiceIfNeeded(intent: Intent?) {
        val taskId = intent?.getStringExtra("extra_task_id") ?: return
        val serviceIntent = Intent(this, DownloadForegroundService::class.java).apply {
            action = DownloadForegroundService.ACTION_TAP
            putExtra(DownloadForegroundService.EXTRA_TASK_ID, taskId)
        }
        startServiceSafely(serviceIntent)
    }

    override fun onDestroy() {
        super.onDestroy()
        safeUnregisterDownloadReceiver()
        coroutineScope.cancel("Activity destroyed")
    }

    private fun getTotalInternalStorageSize(): Long {
        return try {
            val stat = StatFs(filesDir.absolutePath)
            stat.blockCountLong * stat.blockSizeLong
        } catch (e: Exception) { 0 }
    }

    private fun getFreeInternalStorageSize(): Long {
        return try {
            val stat = StatFs(filesDir.absolutePath)
            stat.availableBlocksLong * stat.blockSizeLong
        } catch (e: Exception) { 0 }
    }

    private fun createPinnedShortcut(title: String, iconBase64: String?, url: String) {
        val shortcutIntent = Intent(Intent.ACTION_VIEW).apply {
            data = Uri.parse(url)
            putExtra(WEBSITE_URL_KEY, url)
            setClassName(packageName, componentName.className)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val shortcutManager = getSystemService(ShortcutManager::class.java)
            val icon = iconBase64?.let {
                val decoded = Base64.decode(it, Base64.DEFAULT)
                val bitmap = BitmapFactory.decodeByteArray(decoded, 0, decoded.size)
                Icon.createWithBitmap(Bitmap.createScaledBitmap(bitmap, 512, 512, true))
            } ?: Icon.createWithResource(this, android.R.drawable.sym_def_app_icon)

            shortcutManager.requestPinShortcut(
                ShortcutInfo.Builder(this, url)
                    .setShortLabel(title)
                    .setLongLabel(title)
                    .setIntent(shortcutIntent)
                    .setIcon(icon)
                    .build(),
                null
            )
        } else {
            @Suppress("DEPRECATION")
            sendBroadcast(Intent().apply {
                putExtra(Intent.EXTRA_SHORTCUT_INTENT, shortcutIntent)
                putExtra(Intent.EXTRA_SHORTCUT_NAME, title)
                putExtra(Intent.EXTRA_SHORTCUT_ICON_RESOURCE,
                    Intent.ShortcutIconResource.fromContext(
                        this@MainActivity,
                        android.R.drawable.sym_def_app_icon
                    ))
                action = "com.android.launcher.action.INSTALL_SHORTCUT"
            })
        }
    }

    private fun publishBlobToMediaStore(tempFile: java.io.File, displayName: String, mimeType: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return try {
                val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                if (!downloadsDir.exists()) downloadsDir.mkdirs()
                val destFile = java.io.File(downloadsDir, displayName)
                tempFile.copyTo(destFile, overwrite = true)
                Uri.fromFile(destFile).toString()
            } catch (e: Exception) {
                Log.e(TAG, "Legacy blob publish failed: ${e.message}", e)
                null
            }
        }

        return try {
            val resolver = applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, displayName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
            val itemUri = resolver.insert(collection, values) ?: return null

            resolver.openOutputStream(itemUri)?.use { out ->
                tempFile.inputStream().use { input -> input.copyTo(out, bufferSize = 64 * 1024) }
            } ?: return null

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(itemUri, values, null, null)
            itemUri.toString()
        } catch (e: Exception) {
            Log.e(TAG, "publishBlobToMediaStore failed: ${e.message}", e)
            null
        }
    }
}