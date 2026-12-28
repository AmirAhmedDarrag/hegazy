package com.fonkhana.license

import android.os.Build
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Method channel for environment detection.
/// 
/// Provides environment (dev/prod) to Flutter via MethodChannel.
class EnvironmentChannel {
    companion object {
        private const val CHANNEL = "environment"

        fun setup(flutterEngine: FlutterEngine) {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
                if (call.method == "getEnvironment") {
                    val flavor = BuildConfig.FLAVOR
                    result.success(flavor)
                } else {
                    result.notImplemented()
                }
            }
        }
    }
}
