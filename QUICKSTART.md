# Quick Start Guide

Get your dynamic video wallpaper running in 5 minutes!

## Prerequisites Check

```bash
# Verify macOS version (12.0+)
sw_vers -productVersion

# Check Xcode installation
xcode-select -p
```

## Build & Run (Fastest Way)

```bash
cd VideoWallpaper
xcodebuild -scheme VideoWallpaper -configuration Release build
open ~/Library/Developer/Xcode/DerivedData/VideoWallpaper-*/Build/Products/Release/VideoWallpaper.app
```

## First Time Setup

1. **Look for 🎬 icon in menu bar** (top-right corner)
2. **Click the icon** to open menu
3. **Click "Preferences"**
4. **Click "Select Video"** 
5. **Choose an MP4/MOV file from your computer**
6. **Watch your wallpaper appear!**

## Control Wallpaper

From the menu bar:
- ▶️ **Play** - Start wallpaper
- ⏸️ **Pause** - Pause wallpaper  
- ⏹️ **Stop** - Stop wallpaper
- ⚙️ **Preferences** - Change video file
- ❌ **Quit** - Close app

## Get Test Video (30 seconds)

```bash
# Using FFmpeg (install if needed: brew install ffmpeg)
ffmpeg -f lavfi -i color=c=blue:s=1920x1080:d=30 \
        -f lavfi -i sine=f=440:d=30 \
        -pix_fmt yuv420p \
        ~/test_wallpaper.mp4
```

Or download a sample:
- [Pexels Videos](https://www.pexels.com/videos/) (free MP4s)
- [Pixabay Videos](https://pixabay.com/videos/) (free MP4s)

## Verify It's Working

```bash
# Check if app is running
ps aux | grep VideoWallpaper

# Check menu bar
# Should see film icon (🎬) in menu bar

# Check logs
log stream --predicate 'process == "VideoWallpaper"'
```

## Common First-Time Issues

| Problem | Solution |
|---------|----------|
| No menu bar icon | Wait 5 seconds, check top-right corner |
| Can't find Preferences | Click menu bar icon first |
| Video won't load | Use MP4 format, check file permissions |
| High CPU usage | Use a smaller resolution video |
| App crashes | Delete preferences: `defaults delete com.videowallpaper.app` |

## Next: Optimize Your Video

### Recommended Command

```bash
# Create optimized wallpaper video
ffmpeg -i original.mp4 \
  -s 1920x1080 \
  -r 30 \
  -c:v libx264 \
  -crf 23 \
  -c:a aac \
  -b:a 128k \
  wallpaper.mp4
```

Adjust:
- `-s 1920x1080` to your monitor resolution
- `-r 30` to 24 for lower CPU (or 60 for smoother)
- `-crf 23` to higher number for smaller file (0-51, higher = lower quality)

## Auto-Start on Login

1. Open Preferences
2. Enable **"Launch at Login"**
3. App will now start automatically and show your wallpaper

## Troubleshooting Quick Links

- **Video not showing?** → See SETUP.md "Video Not Appearing"
- **High CPU?** → See SETUP.md "High CPU/GPU Usage"  
- **App crashes?** → See SETUP.md "App Crashes on Launch"
- **Need help?** → Check README.md for full documentation

## Ready to Go!

Your video wallpaper is now set up. Enjoy! 🎬

For advanced features and troubleshooting, see the full documentation:
- **SETUP.md** - Complete setup guide with troubleshooting
- **README.md** - Technical details and architecture
