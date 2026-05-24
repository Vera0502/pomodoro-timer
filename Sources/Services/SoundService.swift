import AppKit

final class SoundService {
    static let shared = SoundService()

    private init() {}

    func playPhaseComplete() {
        NSSound.beep()
    }
}
