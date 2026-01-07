package com.native_android_video_player

import android.app.Activity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding

class NativeAndroidVideoPlayerPlugin : FlutterPlugin, ActivityAware {
    private var activity: Activity? = null
    private var flutterPluginBinding: FlutterPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPluginBinding) {
        flutterPluginBinding = binding
    }

    override fun onDetachedFromEngine(binding: FlutterPluginBinding) {
        flutterPluginBinding = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        registerPlatformView()
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        registerPlatformView()
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    private fun registerPlatformView() {
        val binding = flutterPluginBinding ?: return
        val activity = this.activity ?: return

        binding.platformViewRegistry.registerViewFactory(
            "native_video_player",
            NativeVideoPlayerFactory(
                binding.binaryMessenger,
                activity
            )
        )
    }
}

