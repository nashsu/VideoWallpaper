import Foundation
import AppKit
import Combine
import ServiceManagement

class SystemIntegration: NSObject {
    static let shared = SystemIntegration()
    
    private var observers: Set<AnyCancellable> = []
    
    override init() {
        super.init()
    }
    
    // MARK: - Auto-start / Launch at Login
    
    func setAutoStartEnabled(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            // Use SMAppService for macOS 13+
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                    UserDefaults.standard.set(true, forKey: "autoStartEnabled")
                } else {
                    try SMAppService.mainApp.unregister()
                    UserDefaults.standard.set(false, forKey: "autoStartEnabled")
                }
            } catch {
                print("Error setting auto-start: \(error)")
            }
        } else {
            // Fallback for older macOS versions
            UserDefaults.standard.set(enabled, forKey: "autoStartEnabled")
        }
    }
    
    func isAutoStartEnabled() -> Bool {
        UserDefaults.standard.bool(forKey: "autoStartEnabled")
    }
    
    // MARK: - Screen Lock/Unlock Detection
    
    func setupScreenLockDetection(callback: @escaping (Bool) -> Void) {
        // Monitor display sleep notification
        NotificationCenter.default.addObserver(
            forName: NSWorkspace.screensDidWakeNotification,
            object: nil,
            queue: .main
        ) { _ in
            callback(false) // Screen woke
        }
        
        NotificationCenter.default.addObserver(
            forName: NSWorkspace.screensDidSleepNotification,
            object: nil,
            queue: .main
        ) { _ in
            callback(true) // Screen slept
        }
    }
    
    // MARK: - App Notification Handling
    
    func setupApplicationNotifications(backgroundCallback: @escaping () -> Void, foregroundCallback: @escaping () -> Void) {
        NotificationCenter.default.addObserver(
            forName: NSApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { _ in
            backgroundCallback()
        }
        
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { _ in
            foregroundCallback()
        }
    }
}
