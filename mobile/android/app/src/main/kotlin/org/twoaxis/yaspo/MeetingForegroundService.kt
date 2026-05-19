package org.twoaxis.yaspo

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class MeetingForegroundService : Service() {

    companion object {
        const val CHANNEL_ID = "meeting_channel"
        const val NOTIFICATION_ID = 1001
        const val ACTION_MUTE = "org.twoaxis.yaspo.ACTION_MUTE"
        const val ACTION_HANGUP = "org.twoaxis.yaspo.ACTION_HANGUP"
        const val EXTRA_MEETING_NAME = "meetingName"
        const val EXTRA_MIC_ON = "micOn"

        var eventSink: ((String) -> Unit)? = null
    }

    private val actionReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                ACTION_MUTE -> eventSink?.invoke("mute")
                ACTION_HANGUP -> eventSink?.invoke("hangup")
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(actionReceiver, IntentFilter().apply {
                addAction(ACTION_MUTE)
                addAction(ACTION_HANGUP)
            }, RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            registerReceiver(actionReceiver, IntentFilter().apply {
                addAction(ACTION_MUTE)
                addAction(ACTION_HANGUP)
            })
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val meetingName = intent?.getStringExtra(EXTRA_MEETING_NAME) ?: "Meeting"
        val micOn = intent?.getBooleanExtra(EXTRA_MIC_ON, false) ?: false

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIFICATION_ID,
                buildNotification(meetingName, micOn),
                android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE
            )
        } else {
            startForeground(NOTIFICATION_ID, buildNotification(meetingName, micOn))
        }

        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        unregisterReceiver(actionReceiver)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Active Meeting",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Shown during an active meeting call"
                setSound(null, null)
            }
            getSystemService(NotificationManager::class.java)
                ?.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(meetingName: String, micOn: Boolean): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            0,
            packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val muteIntent = PendingIntent.getBroadcast(
            this,
            1,
            Intent(ACTION_MUTE),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val hangupIntent = PendingIntent.getBroadcast(
            this,
            2,
            Intent(ACTION_HANGUP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val muteLabel = if (micOn) "Mute" else "Unmute"

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(meetingName)
            .setContentText("Meeting in progress")
            .setSmallIcon(R.drawable.ic_notification)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .setSilent(true)
            .addAction(0, muteLabel, muteIntent)
            .addAction(0, "Hang Up", hangupIntent)
            .build()
    }

    fun updateNotification(meetingName: String, micOn: Boolean) {
        val manager = getSystemService(NotificationManager::class.java)
        manager?.notify(NOTIFICATION_ID, buildNotification(meetingName, micOn))
    }
}
