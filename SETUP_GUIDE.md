# Quick Setup Guide

## Using the Plugin in Your App

### Step 1: Add to pubspec.yaml

If the plugin is in the same directory as your app:

```yaml
dependencies:
  native_android_video_player:
    path: ./native_android_video_player
```

If the plugin is in a parent directory:

```yaml
dependencies:
  native_android_video_player:
    path: ../native_android_video_player
```

### Step 2: Run flutter pub get

```bash
flutter pub get
```

### Step 3: Use in Your Code

Replace your existing `NativeAndroidPlayerWidget` imports:

**Before:**
```dart
import 'package:asas_edu_app/features/courses/presentation/widgets/vedio_player/native_android_player_widget.dart';
```

**After:**
```dart
import 'package:native_android_video_player/native_android_video_player.dart';
```

And update the widget name:

**Before:**
```dart
NativeAndroidPlayerWidget(...)
```

**After:**
```dart
NativeAndroidVideoPlayerWidget(...)
```

### Step 4: Remove Old Code (Optional)

Once you've migrated to the plugin, you can remove:

1. `android/app/src/main/kotlin/com/example/asas_edu_app/NativeVideoPlayerView.kt`
2. `android/app/src/main/kotlin/com/example/asas_edu_app/NativeVideoPlayerFactory.kt`
3. The registration code from `MainActivity.kt` (the plugin auto-registers)

### Step 5: Test

Run your app and test video playback. The plugin should work exactly like before, but now it's a reusable package!

## Benefits

✅ **No MainActivity changes needed** - Plugin auto-registers  
✅ **Reusable** - Use in multiple projects  
✅ **Easy updates** - Update once, use everywhere  
✅ **Clean code** - Separates player logic from app code  

## Troubleshooting

### Plugin not found
- Make sure the path in `pubspec.yaml` is correct
- Run `flutter pub get` again
- Check that the plugin directory exists

### Video not playing
- Check that you're on Android (plugin is Android-only)
- Verify the URL and Referer are correct
- Check Android logs for errors

### Build errors
- Clean and rebuild: `flutter clean && flutter pub get`
- Make sure Android SDK is properly configured
- Check that all dependencies are resolved

