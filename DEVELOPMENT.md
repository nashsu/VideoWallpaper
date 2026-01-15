# Development Guide

Complete guide for developers working on the Video Wallpaper app.

## Project Structure

```
VideoWallpaper/
├── VideoWallpaper/                    # Main source code
│   ├── VideoWallpaperApp.swift         # App entry point & AppDelegate
│   ├── VideoPlayerController.swift     # AVPlayer wrapper & video control
│   ├── DesktopWindowManager.swift      # Desktop overlay window management
│   ├── WallpaperManager.swift          # Settings & preferences persistence
│   ├── SystemIntegration.swift         # Screen lock/app lifecycle detection
│   ├── MenuBarView.swift               # SwiftUI menu bar popover
│   ├── PreferencesView.swift           # SwiftUI preferences window
│   └── Assets.xcassets/                # App icons & resources
├── VideoWallpaper.xcodeproj/          # Xcode project configuration
├── README.md                           # User-facing documentation
├── SETUP.md                            # Setup & troubleshooting guide
├── QUICKSTART.md                       # Quick start guide
└── DEVELOPMENT.md                      # This file

```

## Architecture Overview

### Core Components

```
AppDelegate (Entry Point)
    │
    ├── VideoPlayerController (AVQueuePlayer + Looping)
    │   └── Manages: Play, pause, stop, video loading
    │
    ├── DesktopWindowManager (NSWindow at desktop level)
    │   └── Manages: Desktop overlay, window positioning
    │
    ├── WallpaperManager (UserDefaults persistence)
    │   └── Manages: Settings, file paths, preferences
    │
    └── SystemIntegration (Platform integration)
        └── Manages: Auto-start, screen lock, app lifecycle
```

### Data Flow

```
User Action (Menu Click)
    ↓
SwiftUI View (MenuBarView/PreferencesView)
    ↓
AppDelegate Methods
    ↓
Controller Classes (VideoPlayer, DesktopWindow, Wallpaper)
    ↓
Native macOS APIs (AVPlayer, NSWindow, NSWorkspace)
    ↓
Desktop Video Playback
```

## Key Classes & Responsibilities

### VideoPlayerController.swift

**Purpose:** Manage video playback using AVFoundation

**Key Methods:**
- `loadVideo(from:)` - Load and validate video file
- `play()` - Start playback
- `pause()` - Pause playback
- `stop()` - Stop and cleanup
- `getPlayerLayer()` - Get AVPlayerLayer for rendering

**Dependencies:**
- AVFoundation
- Combine (for @Published properties)

**Implementation Details:**
- Uses AVQueuePlayer for seamless looping
- Uses AVPlayerLooper for infinite loop
- Always mutes audio
- Async video loading for responsiveness

### DesktopWindowManager.swift

**Purpose:** Create and manage desktop overlay window

**Key Methods:**
- `showDesktopWindow()` - Create and show desktop window
- `hideDesktopWindow()` - Hide window
- `closeDesktopWindow()` - Clean up resources

**Key Properties:**
- Window level: `kCGDesktopWindowLevel + 1`
- Transparent background
- Disabled mouse events
- Non-interactive

**Implementation Details:**
- Custom NSWindow subclass (DesktopOverlayWindow)
- Positioned behind all other windows
- Spans full screen of primary display
- AVPlayerLayer embedded in window

### WallpaperManager.swift

**Purpose:** Handle user preferences and file validation

**Key Methods:**
- `loadPreferences()` - Load from UserDefaults
- `saveSelectedVideo()` - Persist video selection
- `setAutoStart()` - Configure launch at login
- `isValidVideoFile()` - Validate file format

**Supported Formats:**
- MP4 (.mp4)
- MOV (.mov)
- Matroska (.mkv)
- WebM (.webm)

**Implementation Details:**
- Uses UserDefaults for persistence
- Validates file existence and format
- Handles missing/moved files gracefully

### SystemIntegration.swift

**Purpose:** Handle system-level integration

**Key Methods:**
- `setAutoStartEnabled()` - Register/unregister for auto-start
- `setupScreenLockDetection()` - Monitor screen sleep/wake
- `setupApplicationNotifications()` - Monitor app backgrounding

**System Features:**
- Auto-start (macOS 13+ via SMAppService)
- Screen lock detection (pause video)
- App backgrounding detection (pause video)

### MenuBarView.swift

**Purpose:** SwiftUI menu bar popover UI

**Components:**
- Video title display
- Play/pause/stop controls
- Preferences button
- Quit button

**State Management:**
- @ObservedObject for reactive updates
- Weak reference to AppDelegate

### PreferencesView.swift

**Purpose:** SwiftUI preferences window

**Components:**
- File picker integration
- Video file display
- Settings toggles
- Error messaging

**Features:**
- NSOpenPanel for file selection
- Real-time validation
- Settings persistence
- Error handling

## Development Workflow

### Setting Up Development Environment

1. **Install Xcode 15+**
   ```bash
   xcode-select --install
   ```

2. **Clone/Open Project**
   ```bash
   cd VideoWallpaper
   open VideoWallpaper.xcodeproj
   ```

3. **Build**
   - Xcode: Press `Cmd + B`
   - Terminal: `xcodebuild -scheme VideoWallpaper`

### Building & Testing

**Development Build:**
```bash
xcodebuild -scheme VideoWallpaper -configuration Debug build
```

**Release Build:**
```bash
xcodebuild -scheme VideoWallpaper -configuration Release build
```

**Run from Xcode:**
- Press `Cmd + R` or Product → Run

**Run Built App:**
```bash
open ~/Library/Developer/Xcode/DerivedData/VideoWallpaper-*/Build/Products/Debug/VideoWallpaper.app
```

### Code Style Guidelines

- **Swift Version:** Swift 5.0+
- **Naming:** camelCase for variables/methods, PascalCase for types
- **Indentation:** 4 spaces
- **Line Length:** Keep under 100 characters where practical
- **Comments:** Use `// MARK:` for section comments
- **Error Handling:** Use `try-catch` with informative messages

**Example:**
```swift
// MARK: - Video Playback

func playVideo() {
    do {
        try validateVideo()
        player?.play()
    } catch {
        errorMessage = error.localizedDescription
    }
}
```

### Common Development Tasks

#### Adding a New Feature

1. **Plan the feature:**
   - Where does it fit in architecture?
   - What class/file should it go in?
   - What UI does it need?

2. **Implement:**
   - Add logic to appropriate controller class
   - Add UI to SwiftUI view if needed
   - Update AppDelegate if needed

3. **Test:**
   - Build and run
   - Test edge cases
   - Check memory usage

4. **Document:**
   - Add comments to complex logic
   - Update README if it affects usage

#### Adding System Permissions

1. **Update Info.plist:**
   ```swift
   // In project settings, add key to Info.plist
   // Example: NSVideoDevicesUsageDescription
   ```

2. **Request at Runtime:**
   ```swift
   // Use appropriate APIs (AVCaptureDevice, etc.)
   ```

#### Debugging

**View Logs:**
```bash
log stream --predicate 'process == "VideoWallpaper"' --level debug
```

**Debug Variables:**
```swift
print("Debug: videoPath = \(videoPath ?? "nil")")
```

**Attach Debugger in Xcode:**
- Break on exception: Cmd + 7
- Continue: Cmd + Control + Y
- Step over: F6
- Step into: F7

#### Performance Profiling

1. **CPU/Memory Usage:**
   - Open Activity Monitor
   - Search for "VideoWallpaper"
   - Note CPU % and Memory

2. **Energy Impact:**
   - Activity Monitor → Energy tab
   - Check if app is using significant energy

3. **GPU Usage:**
   - Activity Monitor → GPU tab
   - Monitor Metal GPU usage

### Common Issues & Solutions

#### Compilation Errors

**Error:** "Cannot find type 'X' in scope"
- **Cause:** File not in build target
- **Fix:** Select target → Build Phases → Sources → Add file

**Error:** "Expected argument labels..."
- **Cause:** Parameter order mismatch
- **Fix:** Check initializer signature vs. call site

#### Runtime Issues

**Problem:** Video not loading
```swift
// Debug: Check file path
print("File exists: \(FileManager.default.fileExists(atPath: path))")

// Check video format
let asset = AVAsset(url: url)
let tracks = try? asset.load(.tracks)
```

**Problem:** Window appears but video doesn't show
```swift
// Check AVPlayerLayer is properly configured
print("Layer bounds: \(playerLayer.bounds)")
print("Layer hidden: \(playerLayer.isHidden)")
```

## Testing

### Manual Testing Checklist

- [ ] App launches without errors
- [ ] Menu bar icon appears
- [ ] Can open preferences window
- [ ] Can select video file (MP4)
- [ ] Video appears on desktop
- [ ] Play/pause controls work
- [ ] Stop button works
- [ ] App quits cleanly
- [ ] Settings persist after restart
- [ ] Screen lock pauses video
- [ ] App backgrounding pauses video
- [ ] Auto-start works (macOS 13+)

### Test Video Creation

```bash
# Quick test video (10 seconds, blue)
ffmpeg -f lavfi -i color=c=blue:s=1920x1080:d=10 \
        -f lavfi -i sine=f=440:d=10 \
        ~/test_wallpaper.mp4
```

## Performance Considerations

### CPU Optimization

- **Codec:** H.265 uses less CPU than H.264
- **Resolution:** Don't render 4K to 1080p display
- **Frame Rate:** 24 fps is sufficient for wallpaper
- **Pause Logic:** Pause when screen locks or backgrounded

### Memory Management

- **Clean up AVPlayer:** Deinit properly
- **Don't create multiple players:** Reuse single instance
- **Release window on close:** Prevent memory leaks
- **Monitor with Activity Monitor:** Watch memory growth

### GPU Optimization

- **Metal:** AVPlayer uses Metal for rendering (automatic)
- **VSync:** Synchronized with screen refresh
- **Power:** Minimal battery impact with proper pausing

## Future Enhancements

Potential features for future versions:

1. **Multi-Monitor Support**
   - Individual wallpaper per display
   - Synchronized playback across displays

2. **Advanced Controls**
   - Brightness/opacity adjustment
   - Playback speed control
   - Custom loop points

3. **Visual Effects**
   - Fade transitions between scenes
   - Blur/overlay effects
   - Color grading

4. **Extended Format Support**
   - GIF animation support
   - Live Photo wallpapers
   - Screensaver integration

5. **Cloud Features**
   - Wallpaper library management
   - Cloud sync of preferences
   - Sharing wallpaper collections

6. **Performance**
   - GPU-accelerated effects
   - Adaptive quality based on system load
   - Battery-aware playback

## Release Process

### Steps to Release

1. **Update version:**
   ```
   Marketing Version: 1.0 → 1.1
   Current Project Version: 1 → 2
   ```

2. **Update documentation:**
   - README.md
   - CHANGELOG (add version notes)

3. **Build Release:**
   ```bash
   xcodebuild -scheme VideoWallpaper -configuration Release archive
   ```

4. **Test thoroughly:**
   - Clean build from scratch
   - Test on multiple macOS versions

5. **Create Git tag:**
   ```bash
   git tag -a v1.1 -m "Release v1.1"
   ```

## Resources

- [AVFoundation Documentation](https://developer.apple.com/documentation/avfoundation/)
- [AppKit Documentation](https://developer.apple.com/documentation/appkit/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Xcode Help](https://help.apple.com/xcode/)

## Contributing

For improvements or bug fixes:

1. Create a branch: `git checkout -b feature/my-feature`
2. Make changes and test thoroughly
3. Commit with clear messages
4. Submit PR with description

## Questions?

For development-related questions or to report bugs, feel free to reach out!

---

**Last Updated:** January 2026  
**Current Version:** 1.0
