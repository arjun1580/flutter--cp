package com.example.sad_cp

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val USAGE_CHANNEL = "com.example.sad_cp/app_usage"
    private val LOCK_CHANNEL = "com.example.sad_cp/app_lock"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // EventChannel for usage tracking
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, USAGE_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    AppBlockAccessibilityService.eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    AppBlockAccessibilityService.eventSink = null
                }
            }
        )

        // MethodChannel for updating locked apps list in AccessibilityService
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCK_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "updateLockedApps") {
                @Suppress("UNCHECKED_CAST")
                val lockedApps = call.arguments as? List<String>
                if (lockedApps != null) {
                    AppBlockAccessibilityService.lockedApps = lockedApps.toSet()
                    result.success(true)
                } else {
                    result.error("INVALID_ARGUMENT", "Expected List<String>", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
