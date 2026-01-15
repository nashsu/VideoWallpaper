import SwiftUI

struct MenuBarView: View {
    @ObservedObject var wallpaperManager: WallpaperManager
    @ObservedObject var videoPlayerController: VideoPlayerController
    
    weak var appDelegate: AppDelegate?
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "film.fill")
                    .foregroundColor(.blue)
                Text("Video Wallpaper")
                    .font(.headline)
                Spacer()
            }
            .padding(.bottom, 4)
            
            Divider()
            
            // Current video display
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Video:")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                if let path = wallpaperManager.selectedVideoPath {
                    Text(wallpaperManager.getVideoFileName(path))
                        .font(.system(.caption, design: .monospaced))
                        .lineLimit(2)
                        .truncationMode(.middle)
                } else {
                    Text("No video selected")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            .padding(.vertical, 4)
            
            // Playback controls
            HStack(spacing: 8) {
                Button(action: {
                    if videoPlayerController.isPlaying {
                        videoPlayerController.pause()
                    } else {
                        videoPlayerController.play()
                    }
                }) {
                    Image(systemName: videoPlayerController.isPlaying ? "pause.fill" : "play.fill")
                        .frame(width: 20, height: 20)
                }
                .help(videoPlayerController.isPlaying ? "Pause" : "Play")
                
                Button(action: {
                    videoPlayerController.stop()
                }) {
                    Image(systemName: "stop.fill")
                        .frame(width: 20, height: 20)
                }
                .help("Stop")
                
                Spacer()
            }
            
            Divider()
            
            // Action buttons
            VStack(spacing: 8) {
                Button(action: {
                    appDelegate?.showPreferences()
                }) {
                    HStack {
                        Image(systemName: "gear")
                        Text("Preferences")
                        Spacer()
                    }
                }
                
                Button(action: {
                    appDelegate?.quitApp()
                }) {
                    HStack {
                        Image(systemName: "xmark.circle")
                        Text("Quit")
                        Spacer()
                    }
                }
            }
        }
        .padding(12)
        .frame(width: 280)
    }
}
