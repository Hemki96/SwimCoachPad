import Foundation
import AVFoundation
import UIKit

// MARK: - Haptics and Audio Manager
final class HapticsAudioManager: ObservableObject {
    static let shared = HapticsAudioManager()
    
    private var audioPlayer: AVAudioPlayer?
    private let hapticEngine = UIImpactFeedbackGenerator(style: .medium)
    private let notificationHaptic = UINotificationFeedbackGenerator()
    
    // Remove SwiftUI-specific code
    var isAudioEnabled = true
    
    private init() {
        setupAudioSession()
        prepareHaptics()
    }
    
    // MARK: - Audio Session Setup
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            Logger.app.error("Failed to setup audio session: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Haptics Preparation
    func prepareHaptics() {
        hapticEngine.prepare()
        notificationHaptic.prepare()
    }
    
    // MARK: - Start Beep
    func playStartBeep() {
        playSound(named: "start_beep")
        hapticEngine.impactOccurred(intensity: 0.8)
    }
    
    // MARK: - 5 Second Countdown
    func playCountdownBeep() {
        playSound(named: "countdown_beep")
        hapticEngine.impactOccurred(intensity: 0.6)
    }
    
    // MARK: - Goal Achieved
    func playGoalAchieved() {
        playSound(named: "goal_achieved")
        notificationHaptic.notificationOccurred(.success)
    }
    
    // MARK: - Warning Sound
    func playWarningSound() {
        playSound(named: "warning_beep")
        notificationHaptic.notificationOccurred(.warning)
    }
    
    // MARK: - Error Sound
    func playErrorSound() {
        playSound(named: "error_beep")
        notificationHaptic.notificationOccurred(.error)
    }
    
    // MARK: - Finish Beep
    func playFinishBeep() {
        playSound(named: "finish_beep")
        notificationHaptic.notificationOccurred(.success)
    }
    
    // MARK: - Split Beep
    func playSplitBeep() {
        playSound(named: "split_beep")
        hapticEngine.impactOccurred(intensity: 0.5)
    }
    
    // MARK: - Generic Haptic Feedback
    func lightHaptic() {
        let lightHaptic = UIImpactFeedbackGenerator(style: .light)
        lightHaptic.impactOccurred()
    }
    
    func mediumHaptic() {
        hapticEngine.impactOccurred()
    }
    
    func heavyHaptic() {
        let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)
        heavyHaptic.impactOccurred()
    }
    
    // MARK: - Private Audio Methods
    private func playSound(named soundName: String) {
        guard let soundURL = Bundle.main.url(forResource: soundName, withExtension: "wav") else {
            Logger.app.warning("Sound file \(soundName) not found")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: soundURL)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            Logger.app.error("Failed to play sound \(soundName): \(error.localizedDescription)")
        }
    }
}

// MARK: - Haptic Feedback Extensions
// SwiftUI extensions moved to DesignSystem+SwiftUI.swift

enum HapticFeedback {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
    
    func trigger() {
        let manager = HapticsAudioManager.shared
        
        switch self {
        case .light:
            manager.lightHaptic()
        case .medium:
            manager.mediumHaptic()
        case .heavy:
            manager.heavyHaptic()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
    }
}

// MARK: - Audio Feedback Extensions
// SwiftUI extensions moved to DesignSystem+SwiftUI.swift

enum AudioFeedback {
    case startBeep
    case countdownBeep
    case goalAchieved
    case warning
    case error
    
    func trigger() {
        let manager = HapticsAudioManager.shared
        
        switch self {
        case .startBeep:
            manager.playStartBeep()
        case .countdownBeep:
            manager.playCountdownBeep()
        case .goalAchieved:
            manager.playGoalAchieved()
        case .warning:
            manager.playWarningSound()
        case .error:
            manager.playErrorSound()
        }
    }
}

// MARK: - Combined Feedback
struct FeedbackManager {
    static func startTimer() {
        HapticsAudioManager.shared.playStartBeep()
    }
    
    static func countdown() {
        HapticsAudioManager.shared.playCountdownBeep()
    }
    
    static func goalAchieved() {
        HapticsAudioManager.shared.playGoalAchieved()
    }
    
    static func warning() {
        HapticsAudioManager.shared.playWarningSound()
    }
    
    static func error() {
        HapticsAudioManager.shared.playErrorSound()
    }
}
