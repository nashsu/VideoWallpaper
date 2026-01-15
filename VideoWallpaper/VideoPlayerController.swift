import AVFoundation
import Foundation
import Combine

class VideoPlayerController: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var currentVideoPath: String?
    @Published var errorMessage: String?
    
    private var queuePlayer: AVQueuePlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerLooper: AVPlayerLooper?
    private var timeObserver: Any?
    
    override init() {
        super.init()
        setupPlayer()
    }
    
    private func setupPlayer() {
        queuePlayer = AVQueuePlayer()
        queuePlayer?.isMuted = true  // Always mute for wallpaper
        
        playerLayer = AVPlayerLayer(player: queuePlayer)
        playerLayer?.videoGravity = .resizeAspectFill
    }
    
    func loadVideo(from url: URL) {
        // Validate file exists
        guard FileManager.default.fileExists(atPath: url.path) else {
            self.errorMessage = "Video file not found"
            DispatchQueue.main.async { [weak self] in
                self?.isPlaying = false
            }
            return
        }
        
        let asset = AVAsset(url: url)
        
        Task {
            do {
                let tracks = try await asset.loadTracks(withMediaType: .video)
                
                if tracks.isEmpty {
                    DispatchQueue.main.async { [weak self] in
                        self?.errorMessage = "No video tracks found in file"
                    }
                    return
                }
                
                DispatchQueue.main.async { [weak self] in
                    self?.currentVideoPath = url.path
                    self?.setupPlayerWithAsset(asset)
                    self?.errorMessage = nil
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    self?.errorMessage = "Failed to load video: \(error.localizedDescription)"
                    self?.isPlaying = false
                }
            }
        }
    }
    
    private func setupPlayerWithAsset(_ asset: AVAsset) {
        // Stop current playback
        stop()
        
        // Create player item
        let playerItem = AVPlayerItem(asset: asset)
        
        // Setup looper for seamless looping
        if let queuePlayer = queuePlayer {
            self.playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        }
        
        // Update UI
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = true
        }
    }
    
    func play() {
        guard queuePlayer != nil else {
            errorMessage = "Player not initialized"
            return
        }
        
        queuePlayer?.play()
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = true
            self?.errorMessage = nil
        }
    }
    
    func pause() {
        queuePlayer?.pause()
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
        }
    }
    
    func stop() {
        queuePlayer?.pause()
        playerLooper = nil
        
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
        }
    }
    
    func getPlayerLayer() -> AVPlayerLayer? {
        return playerLayer
    }
    
    deinit {
        stop()
        if let observer = timeObserver {
            queuePlayer?.removeTimeObserver(observer)
        }
    }
}
