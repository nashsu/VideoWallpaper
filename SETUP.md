# Setup Guide - Video Wallpaper macOS App

## Prerequisites

- **macOS 12.0 or later** (macOS Monterey and above)
- **Xcode 15.0 or later** (for building from source)
- **Swift 5.0** (included with Xcode)
- An MP4, MOV, MKV, or WebM video file

## Building the App

### Option 1: Build with Xcode GUI

1. **Open the project:**
   ```bash
   cd VideoWallpaper
   open VideoWallpaper.xcodeproj
   ```

2. **Select a destination:**
   - Choose "My Mac" from the target device dropdown
   - Select "VideoWallpaper" scheme

3. **Build:**
   - Press `Cmd + B` or select Product → Build

4. **Run:**
   - Press `Cmd + R` or select Product → Run

### Option 2: Build from Command Line

```bash
cd VideoWallpaper
xcodebuild -scheme VideoWallpaper -configuration Release build
```

The built app will be located at:
```
~/Library/Developer/Xcode/DerivedData/VideoWallpaper-*/Build/Products/Release/VideoWallpaper.app
```

### Option 3: Archive for Distribution

```bash
cd VideoWallpaper
xcodebuild -scheme VideoWallpaper -configuration Release -archivePath VideoWallpaper.xcarchive archive
```

## First Launch

1. **Open the app:**
   - From Xcode: Press `Cmd + R`
   - Or open the built .app directly

2. **Allow permissions:**
   - macOS may prompt for permissions the first time
   - Click "Open" when prompted

3. **Menu bar icon:**
   - Look for a film icon (🎬) in the menu bar (top-right of screen)
   - Click to open the menu

## Using the App

### Step 1: Select a Video

1. Click the menu bar icon
2. Click **"Preferences"**
3. Click **"Select Video"**
4. Navigate to your MP4/MOV/MKV/WebM file
5. The video path will appear in the preferences window

### Step 2: Apply as Wallpaper

Once you've selected a video:
- The wallpaper will automatically appear on your desktop
- A transparent overlay window displays the video at desktop level
- The video will loop seamlessly

### Step 3: Control Playback

From the menu bar popover:
- **Play Button** (▶️): Resume video playback
- **Pause Button** (⏸️): Pause the video
- **Stop Button** (⏹️): Stop playback
- **Preferences**: Open settings window
- **Quit**: Close the application

## Video Format Requirements

### Recommended Format

- **Container:** MP4 (H.264) or MOV (H.265)
- **Video Codec:** H.264 or H.265 (HEVC)
- **Audio:** Optional (will be muted)
- **Resolution:** 1920×1080 (adjust to your display)
- **Frame Rate:** 24-30 fps (60 fps optional but uses more CPU)
- **File Size:** Under 500 MB for smooth loading

### Creating a Video for Wallpaper

Using FFmpeg:

```bash
# Convert any video to H.264 MP4 (best compatibility)
ffmpeg -i input.mp4 -c:v libx264 -crf 23 -c:a aac -b:a 128k output.mp4

# Or H.265 (better compression)
ffmpeg -i input.mp4 -c:v libx265 -crf 23 -c:a aac -b:a 128k output.mp4

# Resize to 1920x1080 and reduce frame rate
ffmpeg -i input.mp4 -s 1920x1080 -r 30 -c:v libx264 -crf 23 output.mp4

# Loop a short clip endlessly and trim to duration
ffmpeg -loop 1 -i input.mp4 -c:v libx264 -t 60 output.mp4
```

## Settings & Preferences

### Auto-start on Login

In Preferences window:
- Toggle **"Launch at Login"** to start the app automatically
- When enabled, the saved wallpaper will load on next login
- Note: Auto-start is unavailable on macOS below 13.0

### Video Persistence

- Your selected video path is saved automatically
- On next launch, the same video will load
- If the file is deleted/moved, you'll be prompted to select a new one

## Troubleshooting

### Video Not Appearing

**Problem:** Video doesn't show on desktop after selection

**Solutions:**
1. Verify the video file format (MP4/MOV recommended)
2. Check that file permissions allow reading
3. Try a different video file to test
4. In Preferences, reselect the video
5. Restart the app

### High CPU/GPU Usage

**Problem:** App uses too much CPU or GPU

**Solutions:**
1. Use H.265 codec instead of H.264 (better compression)
2. Reduce video resolution to match your display
3. Lower frame rate to 24 fps
4. Reduce file size with FFmpeg compression
5. Close other applications using GPU

### App Crashes on Launch

**Problem:** App crashes immediately after opening

**Solutions:**
1. Delete saved preferences:
   ```bash
   defaults delete com.videowallpaper.app
   ```

2. Remove the app from Applications folder and rebuild from Xcode

3. Check system logs:
   ```bash
   log show --predicate 'process == "VideoWallpaper"' --level debug
   ```

### Video File "Not Found" Error

**Problem:** Error when selecting video file

**Solutions:**
1. Ensure file path doesn't have special characters
2. Check file isn't on external USB (which might unmount)
3. Try moving file to local drive (not network share)
4. Verify read permissions: `ls -l /path/to/video.mp4`

### Menu Bar Icon Not Appearing

**Problem:** Can't find the menu bar icon

**Solutions:**
1. Check if app is actually running: `ps aux | grep VideoWallpaper`
2. Launch app again: `open VideoWallpaper.app`
3. Restart macOS
4. Check if menu bar is full (try hiding some items)

### Wallpaper Disappears Behind Other Apps

**Problem:** Video layer shows but hides behind app windows

**Solutions:**
1. This is expected behavior - video is at desktop level, behind all windows
2. Minimize all windows to see wallpaper
3. Use Mission Control (F3) to see desktop
4. Move wallpaper to secondary monitor if needed

## Performance Optimization

### For Optimal Performance

1. **Use Right Codec:**
   - H.265 (HEVC): Better compression, lower CPU usage
   - H.264: Wider compatibility, higher CPU usage

2. **Match Display Resolution:**
   - Don't use 4K videos on 1080p display
   - Use exact resolution of your display for best performance

3. **Optimal Frame Rate:**
   - 24 fps: Lowest CPU usage, good for most content
   - 30 fps: Standard, minimal CPU impact
   - 60 fps: Only if needed, noticeably higher CPU/GPU usage

4. **File Size:**
   - Target: 100-300 MB for typical 2-3 minute video
   - Larger files take longer to load and use more memory

5. **Pause When Not Needed:**
   - Pause when screen locks automatically
   - Pause when app is backgrounded
   - Manually pause from menu bar when not needed

## System Integration

### Features

- **Screen Lock Detection:** Video automatically pauses when screen locks
- **App Backgrounding:** Video pauses when app goes to background
- **Resume on Unlock:** Video automatically resumes when screen wakes
- **Auto-start:** Can configure to launch automatically on login

### Limitations

- **Single Display:** Current version optimized for single display
- **Full-Screen Apps:** Video stays behind full-screen applications
- **No Native API:** Uses desktop-level overlay instead of native wallpaper

## Advanced Usage

### Creating Seamless Looping Videos

For perfect loops without visible transitions:

1. **Ensure frames match:**
   ```bash
   # Check first and last frames
   ffmpeg -ss 0 -i video.mp4 -vframes 1 -f image2 frame_first.png
   ffmpeg -sseof -5 -i video.mp4 -vframes 1 -f image2 frame_last.png
   ```

2. **Add padding frames:**
   ```bash
   # Duplicate first frame to end for smooth transition
   ffmpeg -i video.mp4 -vf "loop=1:1" output.mp4
   ```

3. **Use fade transitions:**
   ```bash
   ffmpeg -i video.mp4 -vf "fade=t=in:st=0:d=1,fade=t=out:st=58:d=1" output.mp4
   ```

### Custom Compilation Settings

To modify compilation:

1. Open `VideoWallpaper.xcodeproj` in Xcode
2. Select "VideoWallpaper" target
3. Go to Build Settings
4. Modify desired settings
5. Rebuild

## Uninstall

To remove the application:

```bash
# Stop the running app
killall VideoWallpaper

# Remove from Applications
rm -rf "/Applications/VideoWallpaper.app"

# Clear preferences
defaults delete com.videowallpaper.app

# Clean Xcode build directory (optional)
rm -rf ~/Library/Developer/Xcode/DerivedData/VideoWallpaper-*
```

## Getting Help

### Debugging

Enable detailed logging:

```bash
# View app logs
log stream --predicate 'process == "VideoWallpaper"' --level debug

# Run with verbose output
DYLD_PRINT_LIBRARIES=1 open VideoWallpaper.app
```

### Common Issues & Solutions

See **Troubleshooting** section above for common problems and fixes.

### File Issues

If you encounter file-related problems:

```bash
# Check file permissions
ls -la /path/to/video.mp4

# Test video with FFmpeg
ffmpeg -i video.mp4 -f null -

# Get video information
ffprobe -v error -show_entries format=duration,bit_rate video.mp4
```

## Next Steps

1. ✅ Build and launch the app
2. ✅ Select your first video
3. ✅ Enjoy your dynamic wallpaper!
4. Share feedback or report issues if needed

---

**Questions?** Check the README.md for more technical details about the architecture.
