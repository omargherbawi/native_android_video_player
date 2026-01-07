import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'native_android_video_player_widget.dart';

/// Fullscreen Video Player Screen
/// Displays video in landscape orientation with immersive mode
class FullscreenVideoPlayer extends StatefulWidget {
  final String url;
  final String referer;
  final Duration? initialPosition;
  final VoidCallback? onReady;
  final VoidCallback? onEnded;
  final VoidCallback? onBuffering;
  final Function(String)? onError;

  const FullscreenVideoPlayer({
    super.key,
    required this.url,
    required this.referer,
    this.initialPosition,
    this.onReady,
    this.onEnded,
    this.onBuffering,
    this.onError,
  });

  @override
  State<FullscreenVideoPlayer> createState() => _FullscreenVideoPlayerState();
}

class _FullscreenVideoPlayerState extends State<FullscreenVideoPlayer> {
  final GlobalKey<NativeAndroidVideoPlayerWidgetState> _playerKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _enterFullscreen();
  }

  void _enterFullscreen() {
    // Force landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Hide status bar and navigation bar (immersive mode)
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  void _exitFullscreen() {
    // Restore portrait orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    // Show status bar and navigation bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  @override
  void dispose() {
    _exitFullscreen();
    super.dispose();
  }

  Future<Duration?> getCurrentPosition() async {
    return await _playerKey.currentState?.getPosition();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          // Get current position before exiting
          final position = await getCurrentPosition();
          _exitFullscreen();
          // Return position to caller
          if (context.mounted) {
            Navigator.of(context).pop(position);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Video Player
            Center(
              child: Platform.isAndroid
                  ? NativeAndroidVideoPlayerWidget(
                      key: _playerKey,
                      url: widget.url,
                      referer: widget.referer,
                      initialPosition: widget.initialPosition,
                      enableFullscreenNavigation: false, // Disable nested fullscreen
                      showFullscreenButton: false, // Hide fullscreen button in fullscreen mode
                      onReady: widget.onReady,
                      onEnded: () {
                        widget.onEnded?.call();
                        // Auto exit fullscreen when video ends
                        Navigator.of(context).pop();
                      },
                      onBuffering: widget.onBuffering,
                      onError: widget.onError,
                    )
                  : const Center(
                      child: Text(
                        'Fullscreen only available on Android',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
            ),

            // Back button overlay (top-left corner)
            Positioned(
              top: 8,
              left: 8,
              child: SafeArea(
                child: IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 32,
                  ),
                  onPressed: () async {
                    // Get current position before exiting
                    final position = await getCurrentPosition();
                    _exitFullscreen();
                    if (context.mounted) {
                      Navigator.of(context).pop(position);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

