# Native Android Video Player

A high-performance native Android video player plugin for Flutter using ExoPlayer. Optimized for weak devices with HLS/DASH support and custom Referer headers.

## Features

- 🚀 **High Performance** - Optimized for weak devices (MT8788, low-end tablets)
- 📺 **HLS/DASH Support** - Full support for adaptive streaming
- 🔒 **Custom Headers** - Support for Referer headers (perfect for Bunny CDN)
- 🎛️ **Full Controls** - Play, pause, seek, volume control
- 📱 **Fullscreen Mode** - Automatic landscape orientation with immersive mode
- ⚡ **Memory Efficient** - Reduced buffer sizes and optimized rendering
- 🎨 **Customizable** - Show/hide fullscreen button, custom callbacks

## Installation

### Option 1: Local Path (Development)

Add to your `pubspec.yaml`:

```yaml
dependencies:
  native_android_video_player:
    path: ../native_android_video_player
```

### Option 2: Git Repository

```yaml
dependencies:
  native_android_video_player:
    git:
      url: https://github.com/yourusername/native_android_video_player.git
      ref: main
```

### Option 3: Pub.dev (After Publishing)

```yaml
dependencies:
  native_android_video_player: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Usage

### Basic Usage

```dart
import 'package:native_android_video_player/native_android_video_player.dart';

NativeAndroidVideoPlayerWidget(
  url: 'https://example.com/video.m3u8',
  referer: 'https://example.com',
  onReady: () => print('Video ready'),
  onEnded: () => print('Video ended'),
)
```

### Advanced Usage

```dart
NativeAndroidVideoPlayerWidget(
  url: 'https://example.com/video.m3u8',
  referer: 'https://example.com',
  initialPosition: Duration(seconds: 30),
  enableFullscreenNavigation: true,
  showFullscreenButton: true,
  onReady: () {
    print('Video is ready to play');
  },
  onEnded: () {
    print('Video playback ended');
  },
  onBuffering: () {
    print('Video is buffering');
  },
  onError: (error) {
    print('Error: $error');
  },
)
```

### Player Controls

Access player controls through the widget's state:

```dart
final GlobalKey<NativeAndroidVideoPlayerWidgetState> playerKey = GlobalKey();

NativeAndroidVideoPlayerWidget(
  key: playerKey,
  url: 'https://example.com/video.m3u8',
  referer: 'https://example.com',
)

// Later, control the player:
await playerKey.currentState?.play();
await playerKey.currentState?.pause();
await playerKey.currentState?.seekTo(Duration(seconds: 60));
await playerKey.currentState?.setVolume(0.5);
final position = await playerKey.currentState?.getPosition();
final duration = await playerKey.currentState?.getDuration();
final isPlaying = await playerKey.currentState?.isPlaying();
```

## API Reference

### NativeAndroidVideoPlayerWidget

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `url` | `String` | Yes | - | Video URL (supports HLS, DASH, MP4) |
| `referer` | `String` | Yes | - | Referer header value for CDN authentication |
| `initialPosition` | `Duration?` | No | `null` | Initial playback position |
| `onReady` | `VoidCallback?` | No | `null` | Called when video is ready |
| `onEnded` | `VoidCallback?` | No | `null` | Called when video ends |
| `onBuffering` | `VoidCallback?` | No | `null` | Called when buffering starts |
| `onError` | `Function(String)?` | No | `null` | Called on playback error |
| `enableFullscreenNavigation` | `bool` | No | `true` | Enable fullscreen navigation |
| `showFullscreenButton` | `bool` | No | `true` | Show fullscreen button |

### NativeAndroidVideoPlayerWidgetState Methods

- `Future<void> play()` - Start playback
- `Future<void> pause()` - Pause playback
- `Future<void> seekTo(Duration position)` - Seek to position
- `Future<void> setVolume(double volume)` - Set volume (0.0 to 1.0)
- `Future<Duration?> getPosition()` - Get current position
- `Future<Duration?> getDuration()` - Get video duration
- `Future<bool> isPlaying()` - Check if playing
- `Future<void> resetController()` - Reset player controller

## Requirements

- Flutter SDK: >=3.0.0
- Dart SDK: >=3.0.0
- Android: minSdk 26 (Android 8.0)
- Android: compileSdk 34

## Performance Optimizations

This plugin is optimized for weak devices:

- Reduced buffer sizes (3s min, 8s max)
- Disabled back buffer to save memory
- Optimized renderer configuration
- SurfaceView for better performance
- Decoder fallback enabled

## Platform Support

- ✅ Android
- ❌ iOS (not supported)
- ❌ Web (not supported)
- ❌ Desktop (not supported)

## License

MIT License - see LICENSE file for details

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Support

For issues and feature requests, please use the [GitHub Issues](https://github.com/yourusername/native_android_video_player/issues) page.

