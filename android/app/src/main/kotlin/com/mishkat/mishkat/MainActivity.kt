package com.mishkat.mishkat

import android.os.Build
import android.view.WindowManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Main activity extends AudioServiceActivity so recitations keep playing in the background.
class MainActivity : AudioServiceActivity() {
    // Registers the channel that lets the Fajr alarm screen show over the lock screen while it is open.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mishkat/lock_screen").setMethodCallHandler { call, result ->
            when (call.method) {
                "showOverLockScreen" -> {
                    setShowOverLockScreen(call.arguments as? Boolean ?: false)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    // Turns showing over the lock screen and waking the screen on or off.
    private fun setShowOverLockScreen(enabled: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(enabled)
            setTurnScreenOn(enabled)
        } else {
            @Suppress("DEPRECATION")
            val flags = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            if (enabled) window.addFlags(flags) else window.clearFlags(flags)
        }
    }
}
