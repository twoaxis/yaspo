package org.twoaxis.yaspo

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val METHOD_CHANNEL = "org.twoaxis.yaspo/meeting_service"
    private val EVENT_CHANNEL = "org.twoaxis.yaspo/meeting_events"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Method channel — start/stop/update the foreground service
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            METHOD_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" -> {
                    val meetingName = call.argument<String>("meetingName") ?: "Meeting"
                    val micOn = call.argument<Boolean>("micOn") ?: false
                    val intent = Intent(this, MeetingForegroundService::class.java).apply {
                        putExtra(MeetingForegroundService.EXTRA_MEETING_NAME, meetingName)
                        putExtra(MeetingForegroundService.EXTRA_MIC_ON, micOn)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "stopService" -> {
                    stopService(Intent(this, MeetingForegroundService::class.java))
                    result.success(null)
                }
                "updateMicState" -> {
                    val micOn = call.argument<Boolean>("micOn") ?: false
                    val intent = Intent(this, MeetingForegroundService::class.java).apply {
                        putExtra(MeetingForegroundService.EXTRA_MIC_ON, micOn)
                    }
                    startService(intent)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Event channel — streams notification button actions to Flutter
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EVENT_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                MeetingForegroundService.eventSink = { action -> events.success(action) }
            }

            override fun onCancel(arguments: Any?) {
                MeetingForegroundService.eventSink = null
            }
        })
    }
}

