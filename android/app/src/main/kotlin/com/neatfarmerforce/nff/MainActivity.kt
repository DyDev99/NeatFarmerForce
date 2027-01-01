package com.neatfarmerforce.nff

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Read by lib/core/utilities/app_keys.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nff/keys")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "serverHost" -> result.success(BuildConfig.SERVER_HOST)
                    "serverKey" -> result.success(BuildConfig.SERVER_KEY)
                    "satellite" -> result.success(BuildConfig.ESRI_KEY)
                    else -> result.notImplemented()
                }
            }
    }
}
