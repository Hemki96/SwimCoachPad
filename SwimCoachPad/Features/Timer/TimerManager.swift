//
//  TimerManager.swift
//  SwimCoachPad
//
//  Created by Christian Hemker on 25.08.25.
//

import Foundation

@MainActor
class TimerManager: ObservableObject {
    @Published var timeElapsed: TimeInterval = 0
    @Published var isRunning = false
    
    private var timer: Timer?
    private var startTime: Date?
    
    var formattedTime: String {
        let minutes = Int(timeElapsed) / 60
        let seconds = Int(timeElapsed) % 60
        let milliseconds = Int((timeElapsed.truncatingRemainder(dividingBy: 1)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, milliseconds)
    }
    
    func startStop() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }
    
    private func start() {
        isRunning = true
        startTime = Date()
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                guard let startTime = self.startTime else { return }
                self.timeElapsed = Date().timeIntervalSince(startTime)
            }
        }
        
        Logger.app.info("Timer started")
    }
    
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        
        Logger.app.info("Timer stopped at \(self.formattedTime)")
    }
    
    func reset() {
        stop()
        timeElapsed = 0
        
        Logger.app.info("Timer reset")
    }
    
    deinit {
        timer?.invalidate()
    }
}
