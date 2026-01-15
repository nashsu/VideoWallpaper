import AppKit
import AVFoundation

class DesktopWindowManager: NSObject {
    private var desktopWindow: DesktopOverlayWindow?
    private weak var videoPlayerController: VideoPlayerController?
    
    init(videoPlayerController: VideoPlayerController) {
        self.videoPlayerController = videoPlayerController
    }
    
    func showDesktopWindow() {
        if desktopWindow == nil {
            createDesktopWindow()
        }
        
        if let window = desktopWindow {
            window.makeKeyAndOrderFront(nil)
            window.order(.above, relativeTo: 0)
        }
    }
    
    func hideDesktopWindow() {
        desktopWindow?.orderOut(nil)
    }
    
    func closeDesktopWindow() {
        desktopWindow?.close()
        desktopWindow = nil
    }
    
    private func createDesktopWindow() {
        let screenFrame = NSScreen.main?.frame ?? NSRect(x: 0, y: 0, width: 1920, height: 1080)
        
        let window = DesktopOverlayWindow(
            contentRect: screenFrame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false,
            playerLayer: videoPlayerController?.getPlayerLayer()
        )
        
        self.desktopWindow = window
    }
}

// Custom window class for desktop overlay
class DesktopOverlayWindow: NSWindow {
    init(contentRect: NSRect, styleMask: NSWindow.StyleMask, backing: NSWindow.BackingStoreType, defer: Bool, playerLayer: AVPlayerLayer?) {
        super.init(contentRect: contentRect, styleMask: styleMask, backing: backing, defer: `defer`)
        
        self.isOpaque = false
        self.backgroundColor = NSColor.clear
        self.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) + 1)
        self.ignoresMouseEvents = true
        self.isReleasedWhenClosed = false
        
        // Add player layer
        if let playerLayer = playerLayer {
            let contentView = NSView(frame: contentRect)
            contentView.wantsLayer = true
            contentView.layer = CALayer()
            
            playerLayer.frame = contentView.bounds
            playerLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
            contentView.layer?.addSublayer(playerLayer)
            
            self.contentView = contentView
        }
    }
    
    override var canBecomeKey: Bool {
        return false
    }
    
    override var canBecomeMain: Bool {
        return false
    }
}
