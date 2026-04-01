package com.example.sad_cp

import android.accessibilityservice.AccessibilityService
import android.view.accessibility.AccessibilityEvent
import android.content.Intent
import android.util.Log
import io.flutter.plugin.common.EventChannel

class AppBlockAccessibilityService : AccessibilityService() {

    companion object {
        var eventSink: EventChannel.EventSink? = null
        var lockedApps: Set<String> = emptySet()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent) {
        if (event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            val packageName = event.packageName?.toString()
            if (packageName != null) {
                // Send current foreground app package to Flutter
                eventSink?.success(packageName)

                // App Blocking Logic: If app is locked, redirect back to MindLock
                if (lockedApps.contains(packageName)) {
                    val launchIntent = packageManager.getLaunchIntentForPackage("com.example.sad_cp")
                    if (launchIntent != null) {
                        launchIntent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
                        startActivity(launchIntent)
                    }
                }
            }
        }
    }

    override fun onInterrupt() {
        Log.e("MindLock", "Accessibility Service Interrupted")
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d("MindLock", "Accessibility Service Connected")
    }
}
