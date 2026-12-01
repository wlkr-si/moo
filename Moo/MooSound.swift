import AVFoundation

/// Daisy's voice: a bag of real cow moos, picked at random and never the same one twice in a row.
/// About one tap in eight it is a person saying "moo" instead. Every clip is public domain (SOUNDS.md).
/// Ambient session: the silent switch mutes it and it mixes with anything already playing.
@MainActor
enum MooSound {
    private static let cows = (1...12).map { String(format: "cow-%02d", $0) }
    private static let people = (1...3).map { String(format: "human-%02d", $0) }

    private static var player: AVAudioPlayer?
    private static var lastClip: String?

    static func play() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        let pool = Int.random(in: 0..<8) == 0 ? people : cows
        let clip = pool.filter { $0 != lastClip }.randomElement() ?? pool[0]
        guard let url = Bundle.main.url(forResource: clip, withExtension: "caf") else { return }
        lastClip = clip
        player = try? AVAudioPlayer(contentsOf: url)
        player?.volume = 0.8
        player?.play()
    }
}
