import SwiftUI

@main
struct VideoWallpaperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarItem: NSStatusItem?
    var wallpaperManager: WallpaperManager?
    var videoPlayerController: VideoPlayerController?
    var desktopWindowManager: DesktopWindowManager?
    var preferencesWindow: NSWindow?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        setupManagers()
        setupStatusBar()
        setupAppBehavior()
        setupSystemIntegration()
        
        // Load saved wallpaper on startup
        if let savedPath = UserDefaults.standard.string(forKey: "selectedVideoPath"),
           FileManager.default.fileExists(atPath: savedPath) {
            loadAndPlayVideo(from: savedPath)
        }
    }
    
    private func setupManagers() {
        wallpaperManager = WallpaperManager()
        videoPlayerController = VideoPlayerController()
        desktopWindowManager = DesktopWindowManager(videoPlayerController: videoPlayerController!)
    }
    
    private func setupStatusBar() {
        statusBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusBarItem?.button {
            button.image = NSImage(systemSymbolName: "film", accessibilityDescription: "Video Wallpaper")
            button.action = #selector(togglePopover(_:))
            button.target = self
        }
        
        let popover = NSPopover()
        popover.contentViewController = NSHostingController(rootView: MenuBarView(
            wallpaperManager: wallpaperManager!,
            videoPlayerController: videoPlayerController!,
            appDelegate: self
        ))
        popover.behavior = .transient
        
        statusBarItem?.button?.target = self
        statusBarItem?.button?.action = #selector(togglePopover(_:))
        objc_setAssociatedObject(statusBarItem!, "popover", popover, .OBJC_ASSOCIATION_RETAIN)
    }
    
    @objc func togglePopover(_ sender: Any?) {
        guard let button = statusBarItem?.button,
              let popover = objc_getAssociatedObject(statusBarItem!, "popover") as? NSPopover else {
            return
        }
        
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
    
    private func setupAppBehavior() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }
    
    private func setupSystemIntegration() {
        let systemIntegration = SystemIntegration.shared
        
        // Setup screen lock/unlock detection to pause/resume video
        systemIntegration.setupScreenLockDetection { screenLocked in
            if screenLocked {
                self.videoPlayerController?.pause()
            } else {
                self.videoPlayerController?.play()
            }
        }
        
        // Setup app background/foreground notifications
        systemIntegration.setupApplicationNotifications(
            backgroundCallback: {
                self.videoPlayerController?.pause()
            },
            foregroundCallback: {
                self.videoPlayerController?.play()
            }
        )
    }
    
    func loadAndPlayVideo(from path: String) {
        videoPlayerController?.loadVideo(from: URL(fileURLWithPath: path))
        UserDefaults.standard.set(path, forKey: "selectedVideoPath")
        desktopWindowManager?.showDesktopWindow()
        videoPlayerController?.play()
    }
    
    func showPreferences() {
        if preferencesWindow == nil {
            let preferencesView = PreferencesView(
                wallpaperManager: wallpaperManager!,
                appDelegate: self
            )
            
            let hostingController = NSHostingController(rootView: preferencesView)
            let window = NSWindow(contentViewController: hostingController)
            window.title = "Video Wallpaper Preferences"
            window.styleMask = [NSWindow.StyleMask.titled, NSWindow.StyleMask.closable, NSWindow.StyleMask.miniaturizable]
            window.setContentSize(NSSize(width: 500, height: 400))
            window.center()
            
            self.preferencesWindow = window
        }
        
        preferencesWindow?.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }
    
    func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
