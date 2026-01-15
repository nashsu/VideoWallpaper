import Foundation
import AppKit
import Combine

class WallpaperManager: NSObject, ObservableObject {
    @Published var selectedVideoPath: String?
    @Published var isAutoStartEnabled: Bool = false
    @Published var isPaused: Bool = false
    
    override init() {
        super.init()
        loadPreferences()
    }
    
    func loadPreferences() {
        selectedVideoPath = UserDefaults.standard.string(forKey: "selectedVideoPath")
        isAutoStartEnabled = UserDefaults.standard.bool(forKey: "autoStartEnabled")
        isPaused = UserDefaults.standard.bool(forKey: "isPaused")
    }
    
    func saveSelectedVideo(_ path: String?) {
        if let path = path {
            UserDefaults.standard.set(path, forKey: "selectedVideoPath")
            self.selectedVideoPath = path
        } else {
            UserDefaults.standard.removeObject(forKey: "selectedVideoPath")
            self.selectedVideoPath = nil
        }
    }
    
    func setAutoStart(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: "autoStartEnabled")
        self.isAutoStartEnabled = enabled
    }
    
    func setPaused(_ paused: Bool) {
        UserDefaults.standard.set(paused, forKey: "isPaused")
        self.isPaused = paused
    }
    
    // Validate video file
    func isValidVideoFile(_ path: String) -> Bool {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: path) else { return false }
        
        let validExtensions = ["mp4", "mov", "mkv", "webm"]
        let pathExtension = (path as NSString).pathExtension.lowercased()
        
        return validExtensions.contains(pathExtension)
    }
    
    func getVideoFileName(_ path: String) -> String {
        return (path as NSString).lastPathComponent
    }
}
