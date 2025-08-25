//
//  TimerView.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import SwiftUI

struct TimerView: View {
    @StateObject private var timerManager = TimerManager()
    @StateObject private var hapticsManager = HapticsAudioManager.shared
    @StateObject private var accessibilityAnnouncer = AccessibilityAnnouncer.shared
    
    var body: some View {
        VStack(spacing: Constants.Design.sectionSpacing) {
            // Timer Display Card
            Card {
                VStack(spacing: Constants.Design.componentSpacing) {
                    Text("Training Timer")
                        .titleLarge()
                    
                    Text(timerManager.formattedTime)
                        .largeDisplayTimer()
                        .foregroundColor(timerManager.isRunning ? .interactivePrimary : .textPrimary)
                        .animation(.easeInOut(duration: Constants.Animation.progressAnimationDuration), value: timerManager.isRunning)
                }
            }
            .withTimerAccessibility(
                timeElapsed: timerManager.timeElapsed,
                isRunning: timerManager.isRunning
            )
            
            // Controls Section
            VStack(spacing: Constants.Design.componentSpacing) {
                // Start/Stop Button
                PrimaryButton(
                    timerManager.isRunning ? "Stop Timer" : "Start Timer",
                    isEnabled: true,
                    isLoading: false
                ) {
                    timerManager.startStop()
                    
                    // Haptic and audio feedback
                    if timerManager.isRunning {
                        hapticsManager.playStartBeep()
                        accessibilityAnnouncer.announceTimerStart()
                    } else {
                        hapticsManager.mediumHaptic()
                        accessibilityAnnouncer.announceTimerStop()
                    }
                }
                
                // Reset Button
                Button(action: {
                    timerManager.reset()
                    hapticsManager.lightHaptic()
                    accessibilityAnnouncer.announceTimerReset()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2)
                        Text("Reset Timer")
                            .titleSmall()
                    }
                    .foregroundColor(.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: Constants.Design.buttonHeight)
                    .background(
                        RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                            .stroke(Color.borderSecondary, lineWidth: 1)
                    )
                }
                .resetAccessibility()
                .minimumHitTarget()
                .dynamicTypeSupport()
            }
            
            // Progress Indicators (if needed)
            if timerManager.isRunning {
                Card {
                    VStack(alignment: .leading, spacing: Constants.Design.cardSpacing) {
                        Text("Session Progress")
                            .titleSmall()
                        
                        SwimGauge(
                            value: timerManager.timeElapsed,
                            maxValue: 3600, // 1 hour example
                            title: "Time Elapsed",
                            subtitle: "Session in progress",
                            color: .success
                        )
                        .enhancedAccessibility()
                    }
                }
            }
            
            Spacer()
        }
        .padding(Constants.Design.padding)
        .background(Color.backgroundPrimary)
        .navigationTitle("Timer")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            // Prepare haptics when view appears
            hapticsManager.prepareHaptics()
        }
    }
}

#Preview {
    NavigationView {
        TimerView()
    }
}
