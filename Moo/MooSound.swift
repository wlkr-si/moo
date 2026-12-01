import AVFoundation

/// Daisy's voice: a bag of real cow moos, picked at random and never the same one twice in a row.
/// Every clip is public domain (SOUNDS.md).
/// Ambient session: the silent switch mutes it and it mixes with anything already playing.
@MainActor
enum MooSound {
    static let enabledKey = "moo.sound"
    private static let clips = (1...12).map { String(format: "cow-%02d", $0) }

    private static var player: AVAudioPlayer?
    private static var lastClip: String?

    static func play() {
        guard UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        let clip = clips.filter { $0 != lastClip }.randomElement() ?? clips[0]
        guard let url = Bundle.main.url(forResource: clip, withExtension: "caf") else { return }
        lastClip = clip
        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 0.8
        player?.play()
    }
}
