# GitHub Setup Guide

## 📁 Folder to Push

**Push ONLY the `native_android_video_player` folder** - this is your plugin package.

Do NOT push your entire app (`asas_edu_app`). Only push the plugin folder.

## 🚀 Step-by-Step Instructions

### Step 1: Navigate to Plugin Folder

```bash
cd /Users/yazanfarrah/StudioProjects/asas_edu_app/native_android_video_player
```

### Step 2: Initialize Git Repository

```bash
git init
```

### Step 3: Create .gitignore (Already Created)

The `.gitignore` file is already created in the plugin folder.

### Step 4: Add All Files

```bash
git add .
```

### Step 5: Create Initial Commit

```bash
git commit -m "Initial commit: Native Android Video Player plugin"
```

### Step 6: Create GitHub Repository

1. Go to [GitHub.com](https://github.com)
2. Click "New repository"
3. Name it: `native_android_video_player`
4. **Don't** initialize with README (you already have one)
5. Click "Create repository"

### Step 7: Add Remote and Push

GitHub will show you commands. Use these:

```bash
git remote add origin https://github.com/YOUR_USERNAME/native_android_video_player.git
git branch -M main
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.

## 📦 Using the Plugin from GitHub

### In Your App's `pubspec.yaml`

Replace the path dependency with git:

**Before:**
```yaml
dependencies:
  native_android_video_player:
    path: ./native_android_video_player
```

**After:**
```yaml
dependencies:
  native_android_video_player:
    git:
      url: https://github.com/YOUR_USERNAME/native_android_video_player.git
      ref: main  # or 'master' if you use master branch
```

### Update Version in pubspec.yaml

Before pushing, update the homepage in `pubspec.yaml`:

```yaml
homepage: https://github.com/YOUR_USERNAME/native_android_video_player
```

### Run flutter pub get

```bash
cd /Users/yazanfarrah/StudioProjects/asas_edu_app
flutter pub get
```

## 🔄 Updating the Plugin

When you make changes to the plugin:

```bash
cd /Users/yazanfarrah/StudioProjects/asas_edu_app/native_android_video_player
git add .
git commit -m "Description of changes"
git push
```

Then in your app, update the dependency:

```bash
cd /Users/yazanfarrah/StudioProjects/asas_edu_app
flutter pub get
```

Or if you want to use a specific version/tag:

```yaml
dependencies:
  native_android_video_player:
    git:
      url: https://github.com/YOUR_USERNAME/native_android_video_player.git
      ref: v1.0.0  # Use a specific tag
```

## 📋 Quick Command Summary

```bash
# Navigate to plugin folder
cd native_android_video_player

# Initialize git
git init

# Add files
git add .

# Commit
git commit -m "Initial commit: Native Android Video Player plugin"

# Add remote (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/native_android_video_player.git

# Push to GitHub
git branch -M main
git push -u origin main
```

## ✅ What Gets Pushed

The plugin folder contains:
- ✅ `pubspec.yaml` - Plugin configuration
- ✅ `lib/` - Dart code
- ✅ `android/` - Android native code
- ✅ `README.md` - Documentation
- ✅ `CHANGELOG.md` - Version history
- ✅ `.gitignore` - Git ignore rules

## ❌ What NOT to Push

- ❌ Your main app code (`asas_edu_app`)
- ❌ Build artifacts (already in `.gitignore`)
- ❌ IDE files (already in `.gitignore`)

## 🔐 Private vs Public Repository

- **Public**: Anyone can use your plugin
- **Private**: Only you/your team can access it

For private repos, you may need authentication tokens.

## 🎯 Next Steps After Pushing

1. Update your app's `pubspec.yaml` to use git dependency
2. Run `flutter pub get`
3. Test the plugin in your app
4. Share the GitHub link with others who need it!

