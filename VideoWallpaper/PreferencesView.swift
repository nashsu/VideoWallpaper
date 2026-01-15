import SwiftUI
import AppKit

struct PreferencesView: View {
    @ObservedObject var wallpaperManager: WallpaperManager
    @State private var showingFilePicker = false
    @State private var selectedPath: String?
    @State private var errorMessage: String?
    
    weak var appDelegate: AppDelegate?
    
    var body: some View {
        VStack(spacing: 16) {
            // Title
            HStack {
                Text("Preferences")
                    .font(.headline)
                Spacer()
            }
            .padding(.bottom, 4)
            
            Divider()
            
            // Video selection section
            VStack(alignment: .leading, spacing: 8) {
                Text("Video Selection")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Video:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    if let path = wallpaperManager.selectedVideoPath {
                        Text(path)
                            .font(.caption)
                            .lineLimit(2)
                            .truncationMode(.middle)
                            .padding(8)
                            .background(Color(.controlBackgroundColor))
                            .cornerRadius(4)
                    } else {
                        Text("No video selected")
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(8)
                            .background(Color(.controlBackgroundColor))
                            .cornerRadius(4)
                    }
                }
                
                HStack(spacing: 8) {
                    Button(action: {
                        showingFilePicker = true
                    }) {
                        HStack {
                            Image(systemName: "folder.fill")
                            Text("Select Video")
                        }
                    }
                    
                    if wallpaperManager.selectedVideoPath != nil {
                        Button(action: {
                            wallpaperManager.saveSelectedVideo(nil)
                            appDelegate?.videoPlayerController?.stop()
                        }) {
                            Image(systemName: "trash")
                        }
                    }
                    
                    Spacer()
                }
            }
            
            Divider()
            
            // Settings section
            VStack(alignment: .leading, spacing: 8) {
                Text("Settings")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Toggle(isOn: $wallpaperManager.isAutoStartEnabled) {
                    Text("Launch at Login")
                }
                .onChange(of: wallpaperManager.isAutoStartEnabled) { newValue in
                    wallpaperManager.setAutoStart(newValue)
                }
            }
            
            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Spacer()
            
            // Close button
            HStack {
                Spacer()
                Button(action: {
                    closeWindow()
                }) {
                    Text("Close")
                }
            }
        }
        .padding(16)
        .frame(width: 400, height: 350)
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.movie],
            onCompletion: handleFileSelection
        )
    }
    
    private func handleFileSelection(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            let path = url.path
            
            if wallpaperManager.isValidVideoFile(path) {
                wallpaperManager.saveSelectedVideo(path)
                appDelegate?.loadAndPlayVideo(from: path)
                errorMessage = nil
            } else {
                errorMessage = "Invalid video file. Supported: MP4, MOV, MKV, WebM"
            }
        case .failure(let error):
            errorMessage = "Failed to select file: \(error.localizedDescription)"
        }
    }
    
    private func closeWindow() {
        if let window = NSApplication.shared.windows.first(where: { $0.title == "Video Wallpaper Preferences" }) {
            window.close()
        }
    }
}
