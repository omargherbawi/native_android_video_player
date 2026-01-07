import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'fullscreen_video_player.dart';

/// Native Android Video Player Widget
/// Optimized for weak devices with dynamic Referer support for Bunny CDN
class NativeAndroidVideoPlayerWidget extends StatefulWidget {
  final String url;
  final String referer;
  final Duration? initialPosition;
  final VoidCallback? onReady;
  final VoidCallback? onEnded;
  final VoidCallback? onBuffering;
  final Function(String)? onError;
  final bool enableFullscreenNavigation;
  final bool showFullscreenButton;

  const NativeAndroidVideoPlayerWidget({
    super.key,
    required this.url,
    required this.referer,
    this.initialPosition,
    this.onReady,
    this.onEnded,
    this.onBuffering,
    this.onError,
    this.enableFullscreenNavigation = true,
    this.showFullscreenButton = true,
  });

  @override
  State<NativeAndroidVideoPlayerWidget> createState() =>
      NativeAndroidVideoPlayerWidgetState();
}

class NativeAndroidVideoPlayerWidgetState
    extends State<NativeAndroidVideoPlayerWidget> {
  MethodChannel? _methodChannel;
  bool _isInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasSeekToInitialPosition = false;

  @override
  Widget build(BuildContext context) {
    // Only available on Android
    if (!Platform.isAndroid) {
      return const Center(
        child: Text(
          'Native video player is only available on Android',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error: $_errorMessage',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                });
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: PlatformViewLink(
            viewType: 'native_video_player',
            surfaceFactory: (context, controller) {
              return AndroidViewSurface(
                controller: controller as AndroidViewController,
                gestureRecognizers:
                    const <Factory<OneSequenceGestureRecognizer>>{},
                hitTestBehavior: PlatformViewHitTestBehavior.opaque,
              );
            },
            onCreatePlatformView: (params) {
              final view = PlatformViewsService.initSurfaceAndroidView(
                id: params.id,
                viewType: 'native_video_player',
                layoutDirection: TextDirection.ltr,
                creationParams: {'url': widget.url, 'referer': widget.referer},
                creationParamsCodec: const StandardMessageCodec(),
                onFocus: () {
                  params.onFocusChanged(true);
                },
              );

              view.addOnPlatformViewCreatedListener((id) {
                _onPlatformViewCreated(id);
                params.onPlatformViewCreated(id);

                // Hide fullscreen button if requested
                if (!widget.showFullscreenButton) {
                  _hideFullscreenButton();
                }
              });

              view.create();
              return view;
            },
          ),
        ),
        if (_isLoading)
          Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }

  void _onPlatformViewCreated(int id) {
    _methodChannel = MethodChannel('native_video_player_$id');
    _methodChannel!.setMethodCallHandler(_handleMethodCall);
    setState(() {
      _isInitialized = true;
    });
  }

  Future<void> _hideFullscreenButton() async {
    if (_methodChannel == null) return;
    try {
      // Wait a bit to ensure the view is fully created
      await Future.delayed(const Duration(milliseconds: 300));
      await _methodChannel!.invokeMethod('hideFullscreenButton');
    } catch (e) {
      debugPrint('Error hiding fullscreen button: $e');
    }
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onReady':
        setState(() {
          _isLoading = false;
        });

        // Seek to initial position if provided
        if (!_hasSeekToInitialPosition && widget.initialPosition != null) {
          _hasSeekToInitialPosition = true;
          await seekTo(widget.initialPosition!);
        }

        // Hide fullscreen button if requested (call again to ensure it's hidden)
        if (!widget.showFullscreenButton) {
          await _hideFullscreenButton();
        }

        widget.onReady?.call();
        break;
      case 'onEnded':
        widget.onEnded?.call();
        break;
      case 'onBuffering':
        setState(() {
          _isLoading = true;
        });
        widget.onBuffering?.call();
        break;
      case 'onError':
        final errorMessage = call.arguments as String?;
        setState(() {
          _errorMessage = errorMessage ?? 'Unknown error occurred';
          _isLoading = false;
        });
        widget.onError?.call(_errorMessage!);
        break;
      case 'onFullscreenToggle':
        final isFullscreen = call.arguments as bool;
        debugPrint('Fullscreen toggle: $isFullscreen');

        if (widget.enableFullscreenNavigation) {
          // ALWAYS navigate to fullscreen on ANY click
          // This ensures first tap goes to fullscreen immediately

          // Get current position before navigating
          final currentPosition = await getPosition();

          // Pause the current player
          await pause();

          // Navigate to fullscreen screen with landscape orientation
          final returnedPosition = await Navigator.of(context).push<Duration?>(
            MaterialPageRoute(
              builder: (context) => FullscreenVideoPlayer(
                url: widget.url,
                referer: widget.referer,
                initialPosition: currentPosition,
                onReady: widget.onReady,
                onEnded: widget.onEnded,
                onBuffering: widget.onBuffering,
                onError: widget.onError,
              ),
            ),
          );

          // When returning from fullscreen, reset UI and restore position
          if (returnedPosition != null && mounted) {
            // Wait a frame for the widget to be fully visible again
            await Future.delayed(const Duration(milliseconds: 100));
            // Reset the controller to fix fullscreen button state
            await resetController();
            // Restore playback position
            await seekTo(returnedPosition);
            // Don't auto-play, let user decide
          } else if (mounted) {
            // Even if no position, reset the controller
            await resetController();
          }
        }
        break;
    }
  }

  // Player control methods
  Future<void> play() async {
    if (_methodChannel == null || !_isInitialized) return;
    try {
      await _methodChannel!.invokeMethod('play');
    } catch (e) {
      debugPrint('Error playing video: $e');
    }
  }

  Future<void> pause() async {
    if (_methodChannel == null || !_isInitialized) return;
    try {
      await _methodChannel!.invokeMethod('pause');
    } catch (e) {
      debugPrint('Error pausing video: $e');
    }
  }

  Future<void> seekTo(Duration position) async {
    if (_methodChannel == null || !_isInitialized) return;
    try {
      await _methodChannel!.invokeMethod('seekTo', {
        'position': position.inMilliseconds,
      });
    } catch (e) {
      debugPrint('Error seeking video: $e');
    }
  }

  Future<void> setVolume(double volume) async {
    if (_methodChannel == null || !_isInitialized) return;
    try {
      await _methodChannel!.invokeMethod('setVolume', {'volume': volume});
    } catch (e) {
      debugPrint('Error setting volume: $e');
    }
  }

  Future<Duration?> getPosition() async {
    if (_methodChannel == null || !_isInitialized) return null;
    try {
      final position = await _methodChannel!.invokeMethod<int>('getPosition');
      return position != null ? Duration(milliseconds: position) : null;
    } catch (e) {
      debugPrint('Error getting position: $e');
      return null;
    }
  }

  Future<Duration?> getDuration() async {
    if (_methodChannel == null || !_isInitialized) return null;
    try {
      final duration = await _methodChannel!.invokeMethod<int>('getDuration');
      return duration != null ? Duration(milliseconds: duration) : null;
    } catch (e) {
      debugPrint('Error getting duration: $e');
      return null;
    }
  }

  Future<bool> isPlaying() async {
    if (_methodChannel == null || !_isInitialized) return false;
    try {
      final playing = await _methodChannel!.invokeMethod<bool>('isPlaying');
      return playing ?? false;
    } catch (e) {
      debugPrint('Error checking playing state: $e');
      return false;
    }
  }

  Future<void> resetController() async {
    if (_methodChannel == null || !_isInitialized) return;
    try {
      await _methodChannel!.invokeMethod('resetController');
    } catch (e) {
      debugPrint('Error resetting controller: $e');
    }
  }

  @override
  void dispose() {
    _methodChannel?.setMethodCallHandler(null);
    _methodChannel = null;
    super.dispose();
  }
}

