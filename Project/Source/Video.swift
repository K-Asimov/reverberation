import AVFoundation
import QuartzCore

final class BackgroundVideo {
    private let player = AVQueuePlayer()
    private let looper: AVPlayerLooper
    private let layer: AVPlayerLayer

    init(url: URL, scene: CALayer) {
        player.isMuted = true
        looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: url))
        layer = AVPlayerLayer(player: player)
        layer.frame = scene.bounds
        layer.videoGravity = .resizeAspectFill
        scene.insertSublayer(layer, at: 0)
    }

    func update(visible: Bool, moving: Bool) {
        if visible && moving {
            player.play()
        } else {
            player.pause()
        }
    }

    deinit {
        player.pause()
        looper.disableLooping()
        layer.player = nil
        player.removeAllItems()
    }
}
