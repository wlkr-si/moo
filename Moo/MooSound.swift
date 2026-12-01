import AVFoundation

/// The one sound Moo makes, and only when she asks for it by tapping Daisy.
/// Ambient session: the silent switch mutes it and it mixes with anything already playing.
@MainActor
enum MooSound {
    private static var player: AVAudioPlayer?

    static func play() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        if player == nil, let url = Bundle.main.url(forResource: "moo", withExtension: "caf") {
            player = try? AVAudioPlayer(contentsOf: url)
            player?.volume = 0.7
            player?.prepareToPlay()
        }
        player?.currentTime = 0
        player?.play()
    }
}
