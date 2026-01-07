package com.native_android_video_player

import android.app.Activity
import android.content.Context
import android.net.Uri
import android.view.View
import android.widget.FrameLayout
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.ui.PlayerView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView

@UnstableApi
class NativeVideoPlayerView(
    private val context: Context,
    private val viewId: Int,
    private val creationParams: Map<String, Any>?,
    messenger: BinaryMessenger,
    private val activity: Activity
) : PlatformView, MethodChannel.MethodCallHandler {

    private val frameLayout: FrameLayout = FrameLayout(context)
    private var playerView: PlayerView? = null
    private var exoPlayer: ExoPlayer? = null
    private val methodChannel: MethodChannel = MethodChannel(
        messenger,
        "native_video_player_$viewId"
    )
    
    private var isFullscreen = false

    init {
        methodChannel.setMethodCallHandler(this)
        setupPlayer()
    }

    private fun setupPlayer() {
        val url = creationParams?.get("url") as? String ?: return
        val referer = creationParams["referer"] as? String ?: ""

        // Create PlayerView with optimizations for weak devices
        playerView = PlayerView(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            useController = true
            controllerAutoShow = true
            controllerHideOnTouch = true
            
            setFullscreenButtonClickListener { shouldEnterFullscreen ->
                // Always navigate to fullscreen on first click
                // Ignore the shouldEnterFullscreen parameter to avoid toggle behavior
                toggleFullscreen(true)
            }

            // Use SurfaceView for better performance on weak devices
            // (TextureView uses more memory and CPU)
            // Note: SurfaceView is the default, this is explicit
            
            // Set resize mode to fit without cropping
            resizeMode = androidx.media3.ui.AspectRatioFrameLayout.RESIZE_MODE_FIT
            
            // Disable controller animation for performance
            controllerShowTimeoutMs = 3000 // Hide after 3 seconds
            
            // Keep screen on during playback
            keepScreenOn = true
        }

        // Create custom DataSource.Factory with headers
        val dataSourceFactory = DefaultHttpDataSource.Factory()
            .setDefaultRequestProperties(mapOf("Referer" to referer))
            .setAllowCrossProtocolRedirects(true)
            .setConnectTimeoutMs(DefaultHttpDataSource.DEFAULT_CONNECT_TIMEOUT_MILLIS)
            .setReadTimeoutMs(DefaultHttpDataSource.DEFAULT_READ_TIMEOUT_MILLIS)

        // Create ExoPlayer with aggressive optimizations for weak devices (MT8788, etc.)
        exoPlayer = ExoPlayer.Builder(context)
            .setMediaSourceFactory(DefaultMediaSourceFactory(dataSourceFactory))
            .setLoadControl(
                androidx.media3.exoplayer.DefaultLoadControl.Builder()
                    .setBufferDurationsMs(
                        3000,   // Min buffer (reduced for weak devices)
                        8000,   // Max buffer (reduced to save memory)
                        1500,   // Buffer for playback (slightly increased)
                        2500    // Buffer for playback after rebuffer
                    )
                    .setPrioritizeTimeOverSizeThresholds(true) // Better for weak CPUs
                    .setBackBuffer(0, false) // Disable back buffer to save memory
                    .build()
            )
            .setRenderersFactory(
                androidx.media3.exoplayer.DefaultRenderersFactory(context)
                    .setExtensionRendererMode(
                        androidx.media3.exoplayer.DefaultRenderersFactory.EXTENSION_RENDERER_MODE_OFF
                    )
                    .setEnableDecoderFallback(true) // Enable fallback for codec issues
            )
            .build()
            .apply {
                // Aggressive optimizations for weak devices (MT8788, low-end tablets)
                videoScalingMode = C.VIDEO_SCALING_MODE_SCALE_TO_FIT
                
                // Enable video decoder fast forward for smoother playback
                setHandleAudioBecomingNoisy(true)
                
                // Reduce video decoder output buffer count for memory efficiency
                videoChangeFrameRateStrategy = C.VIDEO_CHANGE_FRAME_RATE_STRATEGY_OFF
                
                // Add listener for playback state
                addListener(object : Player.Listener {
                    override fun onPlaybackStateChanged(playbackState: Int) {
                        when (playbackState) {
                            Player.STATE_READY -> {
                                methodChannel.invokeMethod("onReady", null)
                            }
                            Player.STATE_ENDED -> {
                                methodChannel.invokeMethod("onEnded", null)
                            }
                            Player.STATE_BUFFERING -> {
                                methodChannel.invokeMethod("onBuffering", null)
                            }
                            Player.STATE_IDLE -> {
                                // Player is idle (no media loaded or after release)
                                // This is a normal state, no action needed
                                // Just ensure we don't crash by having an empty implementation
                            }
                        }
                    }

                    override fun onPlayerError(error: androidx.media3.common.PlaybackException) {
                        methodChannel.invokeMethod("onError", error.message)
                    }
                })

                // Create and set media item
                val mediaItem = MediaItem.Builder()
                    .setUri(Uri.parse(url))
                    .build()

                setMediaItem(mediaItem)
                prepare()
                playWhenReady = true
            }

        playerView?.player = exoPlayer
        frameLayout.addView(playerView)
    }

    override fun getView(): View = frameLayout

    private fun toggleFullscreen(enterFullscreen: Boolean) {
        isFullscreen = enterFullscreen
        
        // Just notify Flutter - Flutter will handle the navigation and orientation
        activity.runOnUiThread {
            methodChannel.invokeMethod("onFullscreenToggle", enterFullscreen)
        }
    }

    override fun dispose() {
        exoPlayer?.release()
        exoPlayer = null
        playerView?.player = null
        playerView = null
        methodChannel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "play" -> {
                exoPlayer?.play()
                result.success(null)
            }
            "pause" -> {
                exoPlayer?.pause()
                result.success(null)
            }
            "seekTo" -> {
                val position = call.argument<Long>("position") ?: 0L
                exoPlayer?.seekTo(position)
                result.success(null)
            }
            "setVolume" -> {
                val volume = call.argument<Double>("volume") ?: 1.0
                exoPlayer?.volume = volume.toFloat()
                result.success(null)
            }
            "getPosition" -> {
                val position = exoPlayer?.currentPosition ?: 0L
                result.success(position)
            }
            "getDuration" -> {
                val duration = exoPlayer?.duration ?: 0L
                result.success(duration)
            }
            "isPlaying" -> {
                val isPlaying = exoPlayer?.isPlaying ?: false
                result.success(isPlaying)
            }
            "resetController" -> {
                // Hide and show controller to reset fullscreen button state
                playerView?.let { pv ->
                    pv.hideController()
                    pv.postDelayed({
                        pv.showController()
                    }, 100)
                }
                result.success(null)
            }
            "hideFullscreenButton" -> {
                // Hide the fullscreen button (for fullscreen mode)
                playerView?.let { pv ->
                    // Find and hide the fullscreen button
                    pv.post {
                        try {
                            // ExoPlayer's fullscreen button has ID: exo_fullscreen
                            val fullscreenButton = pv.findViewById<View>(
                                androidx.media3.ui.R.id.exo_fullscreen
                            )
                            fullscreenButton?.visibility = View.GONE
                        } catch (e: Exception) {
                            // Fallback: just disable the listener
                            pv.setFullscreenButtonClickListener(null)
                        }
                    }
                }
                result.success(null)
            }
            else -> {
                result.notImplemented()
            }
        }
    }
}

