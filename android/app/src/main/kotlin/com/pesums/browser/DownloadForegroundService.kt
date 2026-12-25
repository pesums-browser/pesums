package com.pesums.browser

import android.os.SystemClock
import android.app.*
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.IBinder
import android.provider.MediaStore
import android.util.Log
import androidx.core.app.NotificationCompat
import kotlinx.coroutines.*
import java.io.RandomAccessFile
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.ConcurrentHashMap
import android.app.PendingIntent

class DownloadForegroundService : Service() {

    companion object {
        const val CHANNEL_ID = "pesums_download_channel"
        const val ACTION_START   = "START"
        const val ACTION_PAUSE   = "PAUSE"
        const val ACTION_RESUME  = "RESUME"
        const val ACTION_CANCEL  = "CANCEL"
        const val ACTION_DISMISS = "DISMISS"
        const val ACTION_STOP    = "STOP"
        const val ACTION_TAP     = "TAP"

        const val EXTRA_URL       = "extra_url"
        const val EXTRA_FILE_PATH = "extra_file_path"
        const val EXTRA_TASK_ID   = "extra_task_id"
        const val EXTRA_MIME_TYPE = "extra_mime_type"

        const val BROADCAST_STATUS = "com.pesums.browser.DOWNLOAD_STATUS"
        const val BROADCAST_TAP    = "com.pesums.browser.DOWNLOAD_NOTIFICATION_TAPPED"

        private const val TAG = "PesumsDownload"

        // Grace period before actually calling stopSelf() once the job list
        // goes empty. A fast pause->cancel->restart (or cancel->new-download)
        // sequence can otherwise race: stopSelf() doesn't kill the service
        // instantly, but a new startForegroundService() arriving on a service
        // that's already mid-teardown can fail to satisfy Android's "must call
        // startForeground() within ~5s" contract, crashing with
        // RemoteServiceException: Context.startForegroundService() did not
        // then call Service.startForeground(). The grace period lets a quick
        // restart cancel the pending stop instead of colliding with it.
        private const val IDLE_STOP_GRACE_MS = 2000L

        // A task that posts the placeholder ("Starting download…") but never
        // receives a single real broadcastStatus() call within this window is
        // treated as dead — no point holding a foreground notification open
        // for a download that never actually started transferring bytes.
        // This is deliberately shorter than the 20s connect-phase timeout in
        // DownloadJobHandle so it acts as a hard ceiling on top of that, not
        // a race against it.
        private const val PLACEHOLDER_TIMEOUT_MS = 15_000L
    }

    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val activeJobs = ConcurrentHashMap<String, DownloadJobHandle>()
    private val lastStateByTask = ConcurrentHashMap<String, String>()

    private data class TaskProgress(val bytesWritten: Long, val totalBytes: Long)
    private val progressByTask = ConcurrentHashMap<String, TaskProgress>()

    // One watchdog per taskId currently sitting on the placeholder notification.
    // Cancelled the moment that task produces its first real status update,
    // or fires and force-cancels the task if it never does.
    private val placeholderWatchdogs = ConcurrentHashMap<String, Job>()

    @Volatile private var foregroundAnchorTaskId: String? = null
    @Volatile private var pendingIdleStopJob: Job? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isStopping = false
        createNotificationChannel()
    }

    @Volatile private var isStopping = false

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (isStopping) {
            Log.w(TAG, "onStartCommand called while stopping — ignoring action=${intent?.action}")
            return START_NOT_STICKY
        }
        val taskId = intent?.getStringExtra(EXTRA_TASK_ID)
        when (intent?.action) {
            ACTION_START -> {
                val url = intent.getStringExtra(EXTRA_URL)
                val displayName = intent.getStringExtra(EXTRA_FILE_PATH)
                val mimeType = intent.getStringExtra(EXTRA_MIME_TYPE) ?: "application/octet-stream"

                if (taskId == null || url == null || displayName == null) {
                    Log.e(TAG, "START missing taskId/url/displayName — ignoring")
                    return START_NOT_STICKY
                }

                cancelPendingIdleStop()

                if (foregroundAnchorTaskId == null) {
                    val notifId = notificationIdFor(taskId)
                    val placeholder = NotificationCompat.Builder(this, CHANNEL_ID)
                        .setContentTitle(displayName)
                        .setContentText("Starting download…")
                        .setSmallIcon(android.R.drawable.stat_sys_download)
                        .setOngoing(true)
                        .setOnlyAlertOnce(true)
                        .build()
                    foregroundAnchorTaskId = taskId
                    startForeground(notifId, placeholder)
                    Log.d(TAG, "[$taskId] became foreground anchor (placeholder, immediate)")
                    armPlaceholderWatchdog(taskId)
                }

                startOrRestartTask(taskId, url, displayName, mimeType)
            }

            ACTION_PAUSE -> {
                if (taskId == null) return START_NOT_STICKY
                activeJobs[taskId]?.pause()
            }

            ACTION_RESUME -> {
                if (taskId == null) return START_NOT_STICKY
                cancelPendingIdleStop()
                activeJobs[taskId]?.resume()
            }

            ACTION_CANCEL -> {
                if (taskId == null) return START_NOT_STICKY
                placeholderWatchdogs.remove(taskId)?.cancel()
                activeJobs[taskId]?.cancel()
                activeJobs.remove(taskId)
                lastStateByTask.remove(taskId)
                progressByTask.remove(taskId)
                onTaskRemoved(taskId)
            }

            ACTION_DISMISS -> {
                if (taskId == null) return START_NOT_STICKY
                placeholderWatchdogs.remove(taskId)?.cancel()
                lastStateByTask.remove(taskId)
                progressByTask.remove(taskId)
                dismissNotification(taskId)
                onTaskRemoved(taskId)
            }

            ACTION_TAP -> {
                if (taskId != null) {
                    val intentOut = Intent(BROADCAST_STATUS).setPackage(packageName)
                    intentOut.putExtra("taskId", taskId)
                    intentOut.putExtra("state", "tapped")
                    intentOut.putExtra("bytesWritten", 0L)
                    intentOut.putExtra("totalBytes", -1L)
                    intentOut.putExtra("percent", 0)
                    sendBroadcast(intentOut)
                    Log.d(TAG, "[$taskId] notification tapped")
                }
            }

            ACTION_STOP -> {
                cancelPendingIdleStop()
                isStopping = true
                placeholderWatchdogs.values.forEach { it.cancel() }
                placeholderWatchdogs.clear()
                activeJobs.keys.toList().forEach { id -> activeJobs[id]?.cancel() }
                activeJobs.clear()
                lastStateByTask.clear()
                progressByTask.clear()
                foregroundAnchorTaskId = null
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
            }
        }
        return START_REDELIVER_INTENT
    }

    /**
     * Starts (or restarts) the countdown for a task currently showing the
     * placeholder notification. If [PLACEHOLDER_TIMEOUT_MS] elapses with no
     * real status ever recorded for this task (i.e. it never actually began
     * transferring), the task is force-cancelled — no sense holding a
     * foreground notification open for a download that never started.
     */
    private fun armPlaceholderWatchdog(taskId: String) {
        placeholderWatchdogs.remove(taskId)?.cancel()
        placeholderWatchdogs[taskId] = serviceScope.launch {
            delay(PLACEHOLDER_TIMEOUT_MS)
            if (lastStateByTask[taskId] == null) {
                Log.w(TAG, "[$taskId] never left placeholder after ${PLACEHOLDER_TIMEOUT_MS}ms — auto-cancelling, nothing to show for it")
                placeholderWatchdogs.remove(taskId)
                activeJobs[taskId]?.cancel()
                activeJobs.remove(taskId)
                lastStateByTask.remove(taskId)
                progressByTask.remove(taskId)
                onTaskRemoved(taskId)
            }
        }
    }

    private fun bytesRemaining(taskId: String): Long {
        val p = progressByTask[taskId] ?: return Long.MAX_VALUE
        if (p.totalBytes <= 0) return Long.MAX_VALUE
        return (p.totalBytes - p.bytesWritten).coerceAtLeast(0)
    }

    private fun pickAnchorCandidate(): String? {
        return activeJobs.keys.maxByOrNull { bytesRemaining(it) }
    }

    private fun ensureForegroundAnchored(taskId: String, notifId: Int, notification: Notification) {
        if (foregroundAnchorTaskId == null) {
            foregroundAnchorTaskId = taskId
            startForeground(notifId, notification)
            Log.d(TAG, "[$taskId] became foreground anchor (fresh)")
        }
    }

    private fun onTaskRemoved(removedTaskId: String) {
        placeholderWatchdogs.remove(removedTaskId)?.cancel()

        if (foregroundAnchorTaskId != removedTaskId) {
            scheduleIdleStopIfEmpty()
            return
        }

        val nextAnchor = pickAnchorCandidate()
        if (nextAnchor == null) {
            foregroundAnchorTaskId = null
            stopForeground(STOP_FOREGROUND_DETACH)
            Log.d(TAG, "anchor task finished, no tasks remain — foreground detached, scheduling debounced stop")
            scheduleIdleStopIfEmpty()
            return
        }

        foregroundAnchorTaskId = nextAnchor
        val notifId = notificationIdFor(nextAnchor)
        val notification = buildNotificationFor(nextAnchor)
        if (notification != null) {
            startForeground(notifId, notification)
            Log.d(TAG, "[$nextAnchor] became foreground anchor (re-anchored from $removedTaskId)")
        } else {
            foregroundAnchorTaskId = null
            stopForeground(STOP_FOREGROUND_REMOVE)
            Log.e(TAG, "[$nextAnchor] selected as anchor but notification build failed — foreground dropped")
        }
    }

    private fun cancelPendingIdleStop() {
        pendingIdleStopJob?.let {
            it.cancel()
            Log.d(TAG, "cancelled pending idle-stop (new work arrived)")
        }
        pendingIdleStopJob = null
        isStopping = false
    }

    private fun scheduleIdleStopIfEmpty() {
        if (activeJobs.isNotEmpty()) return

        pendingIdleStopJob?.cancel()
        pendingIdleStopJob = serviceScope.launch {
            delay(IDLE_STOP_GRACE_MS)
            if (activeJobs.isEmpty()) {
                Log.d(TAG, "idle grace period elapsed with no new work — stopping service")
                isStopping = true
                stopSelf()
            }
        }
    }

    private fun startOrRestartTask(taskId: String, url: String, displayName: String, mimeType: String) {
        if (activeJobs.containsKey(taskId)) {
            Log.w(TAG, "[$taskId] START called but task already tracked — ignoring")
            return
        }

        val tempDir = getExternalFilesDir(null) ?: filesDir
        val tempFile = java.io.File(tempDir, "tmp_$taskId")

        val notifId = notificationIdFor(taskId)
        val handle = DownloadJobHandle(
            taskId = taskId,
            url = url,
            tempFilePath = tempFile.absolutePath,
            displayName = displayName,
            mimeType = mimeType,
            scope = serviceScope,
            notifId = notifId,
            context = applicationContext,
            notify = ::notifyForTask,
            broadcast = ::broadcastStatus,
            publishToDownloads = ::publishToMediaStore,
            onFinished = { removedTaskId ->
                activeJobs.remove(removedTaskId)
                progressByTask.remove(removedTaskId)
                onTaskRemoved(removedTaskId)
            }
        )
        activeJobs[taskId] = handle
        handle.start()

        val notification = buildNotificationFor(taskId)
        if (notification != null && foregroundAnchorTaskId == taskId) {
            getSystemService(NotificationManager::class.java).notify(notifId, notification)
        }
    }

    private fun publishToMediaStore(tempFile: java.io.File, displayName: String, mimeType: String): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return try {
                val downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                if (!downloadsDir.exists()) downloadsDir.mkdirs()
                val destFile = java.io.File(downloadsDir, displayName)
                tempFile.copyTo(destFile, overwrite = true)
                tempFile.delete()
                Uri.fromFile(destFile).toString()
            } catch (e: Exception) {
                Log.e(TAG, "Legacy publish failed: ${e.message}", e)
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
            val itemUri = resolver.insert(collection, values)
                ?: return null.also { Log.e(TAG, "MediaStore insert returned null") }

            resolver.openOutputStream(itemUri)?.use { out ->
                tempFile.inputStream().use { input ->
                    input.copyTo(out, bufferSize = 64 * 1024)
                }
            } ?: return null.also { Log.e(TAG, "MediaStore openOutputStream failed") }

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(itemUri, values, null, null)

            tempFile.delete()
            Log.d(TAG, "Published to MediaStore: $itemUri")
            itemUri.toString()
        } catch (e: Exception) {
            Log.e(TAG, "publishToMediaStore failed: ${e.message}", e)
            null
        }
    }

    private fun notificationIdFor(taskId: String): Int {
        return (taskId.hashCode() and 0x7FFFFFFF) or 0x10000000
    }

    private fun buildCompletedCircleIcon(): Bitmap {
        val size = 96
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val circlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#697074")
            style = Paint.Style.FILL
        }
        canvas.drawCircle(size / 2f, size / 2f, size / 2f, circlePaint)
        val checkPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.WHITE
            style = Paint.Style.STROKE
            strokeWidth = size * 0.09f
            strokeCap = Paint.Cap.ROUND
            strokeJoin = Paint.Join.ROUND
        }
        val path = android.graphics.Path().apply {
            moveTo(size * 0.28f, size * 0.52f)
            lineTo(size * 0.44f, size * 0.68f)
            lineTo(size * 0.74f, size * 0.34f)
        }
        canvas.drawPath(path, checkPaint)
        return bitmap
    }

    private data class NotifDisplayState(
        val fileName: String,
        val contentText: String,
        val progressPercent: Int,
        val indeterminate: Boolean,
        val state: String
    )
    private val lastDisplayByTask = ConcurrentHashMap<String, NotifDisplayState>()

    private fun buildNotificationFor(taskId: String): Notification? {
        val d = lastDisplayByTask[taskId] ?: return null
        return buildNotification(
            taskId, d.fileName, d.contentText, d.progressPercent, d.indeterminate, d.state
        )
    }

    private fun buildNotification(
        taskId: String,
        fileName: String,
        contentText: String,
        progressPercent: Int,
        indeterminate: Boolean,
        state: String
    ): Notification {
        val notifId = notificationIdFor(taskId)
        val isTerminal = state == "completed" || state == "failed" || state == "cancelled"

        val icon = when (state) {
            "paused" -> R.drawable.ic_download_pause
            "completed" -> R.drawable.ic_download_done
            "failed" -> android.R.drawable.stat_sys_warning
            "cancelled" -> R.drawable.ic_download_cancel
            else -> android.R.drawable.stat_sys_download
        }

        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)!!.apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(EXTRA_TASK_ID, taskId)
        }
        val tapPendingIntent = PendingIntent.getActivity(
            this, notifId + 1, launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(fileName)
            .setSmallIcon(icon)
            .setOngoing(!isTerminal)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setContentIntent(tapPendingIntent)
            .setGroup("pesums_download_$taskId")

        if (isTerminal) {
            if (state == "completed") {
                builder.setLargeIcon(buildCompletedCircleIcon())
                builder.setContentText("Download complete • $contentText")
            } else {
                builder.setContentText(
                    when (state) {
                        "failed" -> "Download failed"
                        "cancelled" -> "Cancelled"
                        else -> contentText
                    }
                )
            }
            builder.setProgress(0, 0, false)

            val dismissIntent = Intent(this, DownloadForegroundService::class.java).apply {
                action = ACTION_DISMISS
                putExtra(EXTRA_TASK_ID, taskId)
            }
            val dismissPending = PendingIntent.getService(
                this, notifId + 2, dismissIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            builder.addAction(
                NotificationCompat.Action(
                    android.R.drawable.ic_menu_close_clear_cancel, "Dismiss", dismissPending
                )
            )
        } else {
            builder.setContentText(contentText)
            builder.setStyle(NotificationCompat.BigTextStyle().bigText(contentText))
            builder.setProgress(100, progressPercent.coerceIn(0, 100), indeterminate)

            val pauseResumeAction = if (state == "paused") {
                NotificationCompat.Action(
                    android.R.drawable.ic_media_play, "Resume",
                    actionPendingIntent(taskId, ACTION_RESUME, notifId)
                )
            } else {
                NotificationCompat.Action(
                    android.R.drawable.ic_media_pause, "Pause",
                    actionPendingIntent(taskId, ACTION_PAUSE, notifId)
                )
            }
            val cancelAction = NotificationCompat.Action(
                android.R.drawable.ic_menu_close_clear_cancel, "Cancel",
                actionPendingIntent(taskId, ACTION_CANCEL, notifId)
            )
            builder.addAction(pauseResumeAction)
            builder.addAction(cancelAction)
        }

        return builder.build()
    }

    private fun notifyForTask(
        taskId: String,
        notifId: Int,
        fileName: String,
        contentText: String,
        progressPercent: Int,
        indeterminate: Boolean,
        state: String
    ) {
        lastDisplayByTask[taskId] = NotifDisplayState(fileName, contentText, progressPercent, indeterminate, state)
        val notification = buildNotification(taskId, fileName, contentText, progressPercent, indeterminate, state)
        getSystemService(NotificationManager::class.java).notify(notifId, notification)
        Log.d(TAG, "[$taskId] posted — notifId=$notifId, state=$state")
    }

    private fun actionPendingIntent(taskId: String, action: String, notifId: Int): PendingIntent {
        val intent = Intent(this, DownloadForegroundService::class.java).apply {
            this.action = action
            putExtra(EXTRA_TASK_ID, taskId)
        }
        return PendingIntent.getService(
            this,
            notifId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun broadcastStatus(
        taskId: String,
        state: String,
        bytesWritten: Long,
        totalBytes: Long,
        percent: Int,
        error: String? = null,
        finalUri: String? = null
    ) {
        // First real status for this task — it has left the placeholder
        // state, so the auto-cancel watchdog no longer applies.
        placeholderWatchdogs.remove(taskId)?.cancel()

        lastStateByTask[taskId] = state
        progressByTask[taskId] = TaskProgress(bytesWritten, totalBytes)

       val intent = Intent(BROADCAST_STATUS).setPackage(packageName)
        intent.putExtra("taskId", taskId)
        intent.putExtra("state", state)
        intent.putExtra("bytesWritten", bytesWritten)
        intent.putExtra("totalBytes", totalBytes)
        intent.putExtra("percent", percent)
        if (error != null) intent.putExtra("error", error)
        if (finalUri != null) intent.putExtra("finalUri", finalUri)
        sendBroadcast(intent)
    }

    private fun dismissNotification(taskId: String) {
        getSystemService(NotificationManager::class.java).cancel(notificationIdFor(taskId))
    }

    private fun createNotificationChannel() {
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Pesums Downloads",
            NotificationManager.IMPORTANCE_LOW
        )
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    override fun onDestroy() {
        pendingIdleStopJob?.cancel()
        placeholderWatchdogs.values.forEach { it.cancel() }
        placeholderWatchdogs.clear()
        serviceScope.cancel()
        super.onDestroy()
    }
}

private class DownloadJobHandle(
    private val taskId: String,
    private val url: String,
    private val tempFilePath: String,
    private val displayName: String,
    private val mimeType: String,
    private val scope: CoroutineScope,
    private val notifId: Int,
    private val context: Context,
    private val notify: (taskId: String, notifId: Int, fileName: String, text: String, percent: Int, indeterminate: Boolean, state: String) -> Unit,
    private val broadcast: (taskId: String, state: String, bytesWritten: Long, totalBytes: Long, percent: Int, error: String?, finalUri: String?) -> Unit,
    private val publishToDownloads: (tempFile: java.io.File, displayName: String, mimeType: String) -> String?,
    private val onFinished: (taskId: String) -> Unit
) {
    companion object {
        private const val TAG = "PesumsDownload"

        // Built from parts so no naive syntax highlighter (e.g. a Kotlin
        // file mistakenly rendered with Java/C comment matching) can mistake
        // the slash-star sequence inside this string for a block comment
        // opening. Real compilers never have this problem — it's purely a
        // display issue — but this sidesteps it entirely.
        private val ACCEPT_HEADER_VALUE =
            "text/html,application/xhtml+xml,application/xml;q=0.9,image/webp," + "*" + "/" + "*" + ";q=0.8"

        private const val USER_AGENT_VALUE =
            "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Mobile Safari/537.36"
    }

    @Volatile private var paused = false
    @Volatile private var cancelled = false
    @Volatile private var generation = 0
    @Volatile private var activeConnection: HttpURLConnection? = null

    private var job: Job? = null
    private var bytesWritten: Long = 0L
    private var totalBytes: Long = -1L
    private var lastSampleBytes: Long = 0L
    private var lastSampleTimeMs: Long = 0L

    private val fileName: String get() = displayName

    fun start() {
        val existing = java.io.File(tempFilePath)
        if (existing.exists()) bytesWritten = existing.length()
        broadcast(taskId, "running", bytesWritten, totalBytes, percentNow(), null, null)
        launchLoop()
    }

    fun pause() {
        if (paused || cancelled) return
        paused = true
        generation++

        notify(taskId, notifId, fileName, "Paused", percentNow(), false, "paused")
        broadcast(taskId, "paused", bytesWritten, totalBytes, percentNow(), null, null)
        Log.d(TAG, "[$taskId] paused at $bytesWritten/$totalBytes")

        val conn = activeConnection
        job?.cancel()
        scope.launch {
            runCatching { conn?.disconnect() }
        }
    }

    fun resume() {
        if (!paused || cancelled) return
        paused = false
        generation++

        broadcast(taskId, "running", bytesWritten, totalBytes, percentNow(), null, null)
        Log.d(TAG, "[$taskId] resuming from $bytesWritten/$totalBytes")
        launchLoop()
    }

    fun cancel() {
        cancelled = true
        generation++
        job?.cancel()
        runCatching { activeConnection?.disconnect() }
        java.io.File(tempFilePath).delete()
        notify(taskId, notifId, fileName, "Cancelled", 0, false, "cancelled")
        broadcast(taskId, "cancelled", 0, totalBytes, 0, null, null)
        Log.d(TAG, "[$taskId] cancelled, temp file deleted")
    }

    private fun percentNow(): Int =
        if (totalBytes > 0) ((bytesWritten * 100) / totalBytes).toInt() else 0

    private fun isNetworkAvailable(): Boolean {
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = cm.activeNetwork ?: return false
        val caps = cm.getNetworkCapabilities(network) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }

    private suspend fun awaitNetworkAvailable() {
        if (isNetworkAvailable()) return
        val cm = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        suspendCancellableCoroutine<Unit> { cont ->
            val request = NetworkRequest.Builder()
                .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
                .build()
            val callback = object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) {
                    if (cont.isActive) cont.resume(Unit) { _, _, _ -> }
                }
            }
            cont.invokeOnCancellation {
                runCatching { cm.unregisterNetworkCallback(callback) }
            }
            cm.registerNetworkCallback(request, callback)
        }
    }

    private fun launchLoop() {
        val myGeneration = generation
        job = scope.launch {
            try {
                runLoop(myGeneration)
            } catch (e: CancellationException) {
                // expected on pause/cancel
            } catch (e: Exception) {
                if (myGeneration != generation) return@launch
                Log.e(TAG, "[$taskId] failed: ${e.message}", e)
                notify(taskId, notifId, fileName, "Failed", percentNow(), false, "failed")
                broadcast(taskId, "failed", bytesWritten, totalBytes, percentNow(), e.message, null)
                onFinished(taskId)
            }
        }
    }

    // ── runLoop ──────────────────────────────────────────────────────────
    //
    // Three layers of protection against ever sitting stuck:
    //   1. Browser-like headers so servers don't serve a different
    //      (wrong/stripped) response to a bare HTTP client.
    //   2. Redirects followed manually (capped, logged) + a connect-phase
    //      watchdog so a slow/broken handshake can't hang forever.
    //   3. A stall watchdog on the read loop itself — if bytes stop
    //      progressing for 15s even though the connection is technically
    //      still "running", abort the attempt and let it hit the normal
    //      retry/backoff path.
    // All failures funnel into the same maxAttempts=3 retry/backoff, then a
    // clean terminal "Failed" state — never an indefinite stuck state.
    //
    // On top of this, DownloadForegroundService.armPlaceholderWatchdog()
    // enforces a hard outer ceiling: if this handle never calls broadcast()
    // even once within PLACEHOLDER_TIMEOUT_MS of being started, the service
    // force-cancels it regardless of what state this loop is internally in.

    private suspend fun runLoop(myGeneration: Int) {
                // The native engine only speaks HTTP(S). Anything else can never succeed,
        // so fail clearly now instead of retrying 3 times.
        val scheme = url.substringBefore(':', "").lowercase()
        if (scheme != "http" && scheme != "https") {
            Log.e(TAG, "[$taskId] unsupported link type: $scheme")
            notify(taskId, notifId, fileName, "Failed", percentNow(), false, "failed")
            broadcast(taskId, "failed", bytesWritten, totalBytes, percentNow(), "Unsupported link type ($scheme)", null)
            onFinished(taskId)
            return
        }

        var attempt = 0
        val maxAttempts = 3
        var currentUrl = url
        var lastError: String? = null
        while (attempt < maxAttempts && !cancelled && !paused && myGeneration == generation) {
            attempt++
            Log.d(TAG, "[$taskId] attempt $attempt starting, url=$currentUrl, resumeFrom=$bytesWritten")

            var connection: HttpURLConnection? = null
            var redirectCount = 0

            try {
                var code: Int
                while (true) {
                    val conn = URL(currentUrl).openConnection() as HttpURLConnection
                    conn.connectTimeout = 15_000
                    conn.readTimeout = 30_000
                    conn.instanceFollowRedirects = false

                    conn.setRequestProperty("User-Agent", USER_AGENT_VALUE)
                    conn.setRequestProperty("Accept", ACCEPT_HEADER_VALUE)
                    conn.setRequestProperty("Accept-Language", "en-US,en;q=0.9")

                    activeConnection = conn

                    val isResumeAttempt = bytesWritten > 0
                    if (isResumeAttempt) conn.setRequestProperty("Range", "bytes=$bytesWritten-")

                    val resolvedCode = withTimeoutOrNull(20_000) {
                        conn.connect()
                        conn.responseCode
                    }

                    if (resolvedCode == null) {
                        Log.w(TAG, "[$taskId] connect/header phase timed out (20s) for $currentUrl")
                        runCatching { conn.disconnect() }
                        if (activeConnection === conn) activeConnection = null
                        throw java.io.IOException("Timed out waiting for server response")
                    }

                    Log.d(TAG, "[$taskId] connected, code=$resolvedCode, contentType=${conn.contentType}, " +
                            "contentLength=${conn.contentLength}, contentEncoding=${conn.contentEncoding}")

                    if (resolvedCode in 300..399) {
                        val location = conn.getHeaderField("Location")
                        Log.w(TAG, "[$taskId] redirect ($resolvedCode) -> $location")
                        runCatching { conn.disconnect() }
                        if (activeConnection === conn) activeConnection = null

                        if (location == null) {
                            throw java.io.IOException("Redirect ($resolvedCode) with no Location header")
                        }
                        redirectCount++
                        if (redirectCount > 8) {
                            throw java.io.IOException("Too many redirects ($redirectCount) for $taskId")
                        }
                        currentUrl = java.net.URL(java.net.URL(currentUrl), location).toString()
                        continue
                    }
                    if (resolvedCode >= 400) {
                        runCatching { conn.disconnect() }
                        if (activeConnection === conn) activeConnection = null
                        throw java.io.IOException("Server returned HTTP $resolvedCode")
                    }
                    connection = conn
                    code = resolvedCode
                    break
                }

                val serverHonoredResume = code == HttpURLConnection.HTTP_PARTIAL
                val conn = connection!!

                if (bytesWritten > 0 && !serverHonoredResume) {
                    Log.w(TAG, "[$taskId] server ignored range resume (got $code) — restarting from 0")
                    bytesWritten = 0
                    java.io.File(tempFilePath).delete()
                    broadcast(taskId, "restarting", 0, totalBytes, 0, "Server does not support resume", null)
                }

                if (totalBytes <= 0) {
                    val len = conn.getHeaderField("Content-Length")?.toLongOrNull() ?: -1L
                    totalBytes = if (serverHonoredResume) len + bytesWritten else len
                }

                val raf = RandomAccessFile(tempFilePath, "rw")
                val input = conn.inputStream
                var reachedEof = false
                try {
                    raf.seek(bytesWritten)
                    val buffer = ByteArray(64 * 1024)
                    var lastNotify = System.currentTimeMillis()

                    var lastProgressBytes = bytesWritten
                    var lastProgressMs = System.currentTimeMillis()
                    val stallTimeoutMs = 15_000L

                    while (currentCoroutineContext().isActive && !cancelled && !paused && myGeneration == generation) {
                        val read = input.read(buffer)
                        if (read == -1) {
                            reachedEof = true
                            break
                        }

                        if (myGeneration != generation || cancelled || paused) break

                        raf.write(buffer, 0, read)
                        bytesWritten += read

                        val now = System.currentTimeMillis()

                        if (bytesWritten > lastProgressBytes) {
                            lastProgressBytes = bytesWritten
                            lastProgressMs = now
                        } else if (now - lastProgressMs > stallTimeoutMs) {
                            Log.w(TAG, "[$taskId] stalled — no byte progress for ${stallTimeoutMs}ms, aborting attempt")
                            throw java.io.IOException("Download stalled (no progress for ${stallTimeoutMs / 1000}s)")
                        }

                        if (now - lastNotify >= 800) {
                            notify(taskId, notifId, fileName,
                                "${formatBytes(bytesWritten)} / ${formatBytes(totalBytes)}\n${formatEta()}",
                                percentNow(), totalBytes <= 0, "running")
                            broadcast(taskId, "running", bytesWritten, totalBytes, percentNow(), null, null)
                            lastNotify = now
                        }
                    }
                } finally {
                    runCatching { raf.close() }
                    runCatching { input.close() }
                }
                runCatching { conn.disconnect() }
                if (activeConnection === conn) activeConnection = null

                if (cancelled || paused || myGeneration != generation) return

                if ((totalBytes in 1..bytesWritten) || (reachedEof && bytesWritten > 0)) {
                    if (totalBytes <= 0) totalBytes = bytesWritten
                    Log.d(TAG, "[$taskId] transfer complete: $bytesWritten bytes, publishing to Downloads")

                    val finalUri = publishToDownloads(java.io.File(tempFilePath), displayName, mimeType)

                    if (finalUri == null) {
                        Log.e(TAG, "[$taskId] MediaStore publish failed")
                        notify(taskId, notifId, fileName, "Failed to save", percentNow(), false, "failed")
                        broadcast(taskId, "failed", bytesWritten, totalBytes, percentNow(), "Failed to save to Downloads", null)
                        onFinished(taskId)
                        return
                    }

                    Log.d(TAG, "[$taskId] published: $finalUri")
                    notify(taskId, notifId, fileName, formatBytes(bytesWritten), 100, false, "completed")
                    broadcast(taskId, "completed", bytesWritten, totalBytes, 100, null, finalUri)
                    onFinished(taskId)
                    return
                }
                Log.w(TAG, "[$taskId] connection ended early (no EOF, totalBytes=$totalBytes, bytesWritten=$bytesWritten), retrying")
                           lastError = "Connection closed before the file finished"
            } catch (e: Exception) {
             lastError = e.message ?: e.javaClass.simpleName
                Log.w(TAG, "[$taskId] attempt $attempt error: ${e.message}")
                runCatching { connection?.disconnect() }
                if (activeConnection === connection) activeConnection = null
                if (cancelled || paused || myGeneration != generation) return

                if ((e is java.net.UnknownHostException || e is java.net.SocketException) && !isNetworkAvailable()) {
                    Log.w(TAG, "[$taskId] no network connectivity — waiting for reconnect, not counted as a failed attempt")
                    attempt--
                    broadcast(taskId, "waitingForNetwork", bytesWritten, totalBytes, percentNow(), "Waiting for internet connection", null)
                    awaitNetworkAvailable()
                    if (cancelled || paused || myGeneration != generation) return
                    broadcast(taskId, "running", bytesWritten, totalBytes, percentNow(), null, null)
                    continue
                }
            }

            if (cancelled || paused || myGeneration != generation) return

            val backoff = minOf(2000L * (1 shl (attempt - 1)), 30_000L)
            broadcast(taskId, "waitingToRetry", bytesWritten, totalBytes, percentNow(), null, null)
            delay(backoff)
        }

          if (!cancelled && !paused && myGeneration == generation) {
            val reason = lastError ?: "Download failed"
            Log.e(TAG, "[$taskId] failed after $maxAttempts attempts: $reason")
            notify(taskId, notifId, fileName, "Failed", percentNow(), false, "failed")
            broadcast(taskId, "failed", bytesWritten, totalBytes, percentNow(), reason, null)
            onFinished(taskId)
        }

        
    }

    private fun formatEta(): String {
        val now = System.currentTimeMillis()
        if (lastSampleTimeMs == 0L) {
            lastSampleBytes = bytesWritten
            lastSampleTimeMs = now
            return "Calculating…"
        }

        val deltaBytes = bytesWritten - lastSampleBytes
        val deltaMs = now - lastSampleTimeMs
        lastSampleBytes = bytesWritten
        lastSampleTimeMs = now

        if (totalBytes <= 0 || deltaMs <= 0 || deltaBytes <= 0) return "Calculating…"

        val bytesPerSecond = deltaBytes * 1000.0 / deltaMs
        val remaining = totalBytes - bytesWritten
        if (bytesPerSecond <= 0) return "Calculating…"

        val secondsLeft = (remaining / bytesPerSecond).toInt()
        return when {
            secondsLeft < 60 -> "$secondsLeft sec left"
            secondsLeft < 3600 -> "${(secondsLeft / 60)} min left"
            else -> "${secondsLeft / 3600}h ${(secondsLeft % 3600) / 60}m left"
        }
    }

    private fun formatBytes(bytes: Long): String {
        if (bytes < 0) return "?"
        if (bytes < 1024) return "$bytes B"
        val kb = bytes / 1024.0
        if (kb < 1024) return "%.1f KB".format(kb)
        val mb = kb / 1024.0
        if (mb < 1024) return "%.1f MB".format(mb)
        val gb = mb / 1024.0
        return "%.2f GB".format(gb)
    }
}