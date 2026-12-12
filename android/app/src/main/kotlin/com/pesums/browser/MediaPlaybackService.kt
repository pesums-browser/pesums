package com.pesums.browser

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Build
import android.os.Bundle
import android.os.IBinder
import android.util.Base64
import android.util.Log

class MediaPlaybackService : Service() {

    companion object {
        const val CHANNEL_ID = "pesums_media_channel"
        const val NOTIF_ID = 0x20000001
        const val ACTION_UPDATE = "MEDIA_UPDATE"
        const val ACTION_PLAY = "MEDIA_PLAY"
        const val ACTION_PAUSE = "MEDIA_PAUSE"
        const val ACTION_NEXT = "MEDIA_NEXT"
        const val ACTION_PREV = "MEDIA_PREV"
        const val ACTION_REWIND = "MEDIA_REWIND"
        const val ACTION_FORWARD = "MEDIA_FORWARD"
        const val ACTION_CLOSE = "MEDIA_CLOSE"   // stop button: pause + remove notification
        const val ACTION_STOP = "MEDIA_STOP"     // only remove notification
        private const val SEEK_MS = 10_000L
        private const val TAG = "PesumsMedia"

        @Volatile var running = false
                @Volatile var dismissed = false
        @Volatile var commandSink: ((String, Long) -> Unit)? = null
    }

    private var session: MediaSession? = null
    private var isForeground = false
    private var everForeground = false
    private var title = ""
    private var artist = ""
    private var pos = 0L
    private var dur = -1L
    private var rate = 1f
    private var canNext = false
    private var canPrev = false
    private var artKey = ""
    private var art: Bitmap? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        running = true
        val ch = NotificationChannel(CHANNEL_ID, "Pesums Media", NotificationManager.IMPORTANCE_LOW)
        ch.setShowBadge(false)
        getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_UPDATE -> handleUpdate(intent)
            ACTION_PLAY -> command("play")
            ACTION_PAUSE -> command("pause")
            ACTION_NEXT -> command("next")
            ACTION_PREV -> command("prev")
            ACTION_REWIND -> command("seekby", -SEEK_MS)
            ACTION_FORWARD -> command("seekby", SEEK_MS)
            ACTION_CLOSE -> closeNow()
            ACTION_STOP -> shutDown()
            else -> if (session == null) shutDown()
        }
        return START_NOT_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        shutDown()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        running = false
        runCatching { session?.release() }
        session = null
        super.onDestroy()
    }

    private fun command(cmd: String, p: Long = 0L) {
        if (session == null) { shutDown(); return }   // stale notification tap
        commandSink?.invoke(cmd, p)
    }

    private fun closeNow() {
        commandSink?.invoke("pause", 0L)
        shutDown()
    }

    private fun ensureSession(): MediaSession {
        session?.let { return it }
        val s = MediaSession(this, "PesumsMedia")
        s.setCallback(object : MediaSession.Callback() {
            override fun onPlay() = command("play")
            override fun onPause() = command("pause")
            override fun onStop() = closeNow()
            override fun onSkipToNext() = command("next")
            override fun onSkipToPrevious() = command("prev")
            override fun onSeekTo(pos: Long) = command("seek", pos)
            override fun onCustomAction(action: String, extras: Bundle?) {
                when (action) {
                    "rewind" -> command("seekby", -SEEK_MS)
                    "forward" -> command("seekby", SEEK_MS)
                    "stop" -> closeNow()
                }
            }
        })
        s.setSessionActivity(openAppIntent())
        session = s
        return s
    }

    private fun handleUpdate(i: Intent) {
                val playing = i.getStringExtra("state") == "playing"
        if (playing) dismissed = false
        else if (dismissed) { if (session == null) stopSelf(); return }
        title = i.getStringExtra("title") ?: ""
        artist = i.getStringExtra("artist") ?: ""
        pos = i.getLongExtra("pos", 0L)
        dur = i.getLongExtra("dur", -1L)
        rate = i.getFloatExtra("rate", 1f)
        canNext = i.getBooleanExtra("next", false)
        canPrev = i.getBooleanExtra("prev", false)

        val artStr = i.getStringExtra("art") ?: ""
        if (artStr != artKey) {
            artKey = artStr
            art = if (artStr.isEmpty()) null else runCatching {
                val bytes = Base64.decode(artStr, Base64.DEFAULT)
                BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
            }.getOrNull()
        }

        val s = ensureSession()

        val md = MediaMetadata.Builder()
            .putString(MediaMetadata.METADATA_KEY_TITLE, title)
            .putString(MediaMetadata.METADATA_KEY_ARTIST, artist)
        if (dur > 0) md.putLong(MediaMetadata.METADATA_KEY_DURATION, dur)
        art?.let {
            md.putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, it)
            md.putBitmap(MediaMetadata.METADATA_KEY_ART, it)
        }
        s.setMetadata(md.build())

        var actions = PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or PlaybackState.ACTION_PLAY_PAUSE
        if (dur > 0) actions = actions or PlaybackState.ACTION_SEEK_TO
        if (canNext) actions = actions or PlaybackState.ACTION_SKIP_TO_NEXT
        if (canPrev) actions = actions or PlaybackState.ACTION_SKIP_TO_PREVIOUS
        val pb = PlaybackState.Builder()
            .setActions(actions)
            .setState(
                if (playing) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED,
                if (dur > 0) pos else PlaybackState.PLAYBACK_POSITION_UNKNOWN,
                if (playing) rate else 0f
            )
        if (!canPrev) pb.addCustomAction("rewind", "Back 10 seconds", R.drawable.pm_rewind)
        if (!canNext) pb.addCustomAction("forward", "Forward 10 seconds", R.drawable.pm_forward)
        pb.addCustomAction("stop", "Stop", R.drawable.pm_stop)
        s.setPlaybackState(pb.build())
        s.isActive = true

        show(buildNotification(playing), playing)
    }

    private fun show(n: Notification, playing: Boolean) {
        val nm = getSystemService(NotificationManager::class.java)
        if (playing) {
            if (!isForeground) {
                try {
                    startForeground(NOTIF_ID, n)
                    isForeground = true
                    everForeground = true
                } catch (e: Exception) {
                    Log.w(TAG, "startForeground not allowed now", e)
                    if (!everForeground) { shutDown(); return }
                    nm.notify(NOTIF_ID, n)
                }
            } else {
                nm.notify(NOTIF_ID, n)
            }
        } else {
            if (isForeground) {
                stopForeground(STOP_FOREGROUND_DETACH)
                isForeground = false
            }
            nm.notify(NOTIF_ID, n)
        }
    }

    @Suppress("DEPRECATION")
    private fun buildNotification(playing: Boolean): Notification {
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            Notification.Builder(this, CHANNEL_ID) else Notification.Builder(this)

        b.setSmallIcon(if (playing) R.drawable.pm_play else R.drawable.pm_pause)
            .setContentTitle(if (title.isBlank()) "Pesums" else title)
            .setContentText(artist)
            .setContentIntent(openAppIntent())
            .setDeleteIntent(servicePI(ACTION_STOP, 5))
            .setOngoing(playing)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setCategory(Notification.CATEGORY_TRANSPORT)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
        art?.let { b.setLargeIcon(it) }

        if (canPrev) b.addAction(R.drawable.pm_prev, "Previous", servicePI(ACTION_PREV, 1))
        else b.addAction(R.drawable.pm_rewind, "Back 10 seconds", servicePI(ACTION_REWIND, 6))

        if (playing) b.addAction(R.drawable.pm_pause, "Pause", servicePI(ACTION_PAUSE, 2))
        else b.addAction(R.drawable.pm_play, "Play", servicePI(ACTION_PLAY, 3))

        if (canNext) b.addAction(R.drawable.pm_next, "Next", servicePI(ACTION_NEXT, 4))
        else b.addAction(R.drawable.pm_forward, "Forward 10 seconds", servicePI(ACTION_FORWARD, 7))

        b.addAction(R.drawable.pm_stop, "Stop", servicePI(ACTION_CLOSE, 8))

        b.setStyle(
            Notification.MediaStyle()
                .setMediaSession(session?.sessionToken)
                .setShowActionsInCompactView(0, 1, 2)
        )
        return b.build()
    }

    private fun servicePI(action: String, code: Int): PendingIntent =
        PendingIntent.getService(
            this, code,
            Intent(this, MediaPlaybackService::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private fun openAppIntent(): PendingIntent {
        val launch = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        return PendingIntent.getActivity(
            this, 100, launch ?: Intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun shutDown() {
                dismissed = true
        runCatching { stopForeground(STOP_FOREGROUND_REMOVE) }
        getSystemService(NotificationManager::class.java).cancel(NOTIF_ID)
        isForeground = false
        runCatching { session?.isActive = false; session?.release() }
        session = null
        stopSelf()
    }
}