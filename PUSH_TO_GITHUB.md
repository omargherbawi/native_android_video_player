# 🚀 Push to GitHub - Quick Guide

## 📁 Which Folder to Push?

**Push ONLY this folder:**
```
native_android_video_player/
```

**DO NOT push:**
- ❌ The entire `asas_edu_app` folder
- ❌ Your main app code
- ❌ Other project files

## ⚡ Quick Commands

Run these commands in your terminal:

```bash
# 1. Navigate to the plugin folder
cd /Users/yazanfarrah/StudioProjects/asas_edu_app/native_android_video_player

# 2. Initialize git (if not already done)
git init

# 3. Add all files
git add .

# 4. Commit
git commit -m "Initial commit: Native Android Video Player plugin"

# 5. Create repository on GitHub first, then:
# Replace YOUR_USERNAME with your GitHub username
git remote add origin https://github.com/YOUR_USERNAME/native_android_video_player.git

# 6. Push to GitHub
git branch -M main
git push -u origin main
```

## 📝 Before Pushing - Update pubspec.yaml

Update the homepage URL in `pubspec.yaml`:

```yaml
homepage: https://github.com/YOUR_USERNAME/native_android_video_player
```

Replace `YOUR_USERNAME` with your actual GitHub username.

## 🔗 After Pushing - Use in Your App

In your app's `pubspec.yaml`, change from:

```yaml
dependencies:
  native_android_video_player:
    path: ./native_android_video_player
```

To:

```yaml
dependencies:
  native_android_video_player:
    git:
      url: https://github.com/YOUR_USERNAME/native_android_video_player.git
      ref: main
```

Then run:
```bash
flutter pub get
```

## ✅ That's It!

Your plugin is now on GitHub and can be used in any Flutter project!

