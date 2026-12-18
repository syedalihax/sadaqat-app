package com.sadaqat.sadaqat_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    @Suppress("OVERRIDE_DEPRECATION")
    override fun onBackPressed() {
        flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
            MethodChannel(
                messenger,
                "com.sadaqat/sadaqat_back",
            ).invokeMethod("backPressed", null)
        }
    }
}
