//
//  Constants.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import Foundation
import SwiftUI

enum Constants {
    enum App {
        static let name = "SwimCoachPad"
        static let version = "1.0.0"
        static let minimumIOSVersion = "18.5"
    }
    
    enum Design {
        static let cornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
        static let spacing: CGFloat = 8
        
        // MARK: - Design System Constants
        static let buttonHeight: CGFloat = 64 // XXL size for accessibility
        static let minimumHitTarget: CGFloat = 48
        static let recommendedHitTarget: CGFloat = 60
        
        // MARK: - Typography Sizes
        static let largeDisplayTimerSize: CGFloat = 72
        static let titleLargeSize: CGFloat = 34
        static let titleMediumSize: CGFloat = 28
        static let titleSmallSize: CGFloat = 22
        static let bodyLargeSize: CGFloat = 17
        static let bodyMediumSize: CGFloat = 15
        static let bodySmallSize: CGFloat = 13
        static let captionSize: CGFloat = 12
        static let captionSmallSize: CGFloat = 11
        
        // MARK: - Component Spacing
        static let componentSpacing: CGFloat = 16
        static let sectionSpacing: CGFloat = 24
        static let cardSpacing: CGFloat = 12
        
        // MARK: - Shadow
        static let shadowRadius: CGFloat = 2
        static let shadowOpacity: Double = 0.1
        static let shadowOffset = CGSize(width: 0, height: 1)
    }
    
    enum Animation {
        static let defaultDuration: TimeInterval = 0.3
        static let springResponse: Double = 0.6
        static let springDampingFraction: Double = 0.8
        
        // MARK: - Design System Animations
        static let buttonPressDuration: TimeInterval = 0.1
        static let progressAnimationDuration: TimeInterval = 0.3
        static let hapticDelay: TimeInterval = 0.05
    }
    
    enum Accessibility {
        static let minimumHitTargetSize: CGFloat = 48
        static let recommendedHitTargetSize: CGFloat = 60
        static let voiceOverDelay: TimeInterval = 0.5
        static let announcementDelay: TimeInterval = 1.0
    }
    
    enum Audio {
        static let startBeepFileName = "start_beep"
        static let countdownBeepFileName = "countdown_beep"
        static let goalAchievedFileName = "goal_achieved"
        static let warningBeepFileName = "warning_beep"
        static let errorBeepFileName = "error_beep"
        static let audioFileExtension = "wav"
    }
}
