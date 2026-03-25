//
//  TimerState.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI
// ══════════════════════════════════════════════════════════
//  TIMER STATE (in-memory only)
// ══════════════════════════════════════════════════════════
@Observable
class TimerState {
    var isRunning = false
    var secondsElapsed = 0
    var workoutName = ""
    var phase: TimerPhase = .work
    var workSeconds = 40
    var restSeconds = 20
    var currentRound = 1
    var totalRounds = 8
    private var timer: Timer?

    var phaseMax: Int { phase == .work ? workSeconds : restSeconds }
    var progress: Double { phaseMax > 0 ? Double(secondsElapsed) / Double(phaseMax) : 0 }
    var remaining: Int { phaseMax - secondsElapsed }

    func start(name: String, work: Int = 40, rest: Int = 20, rounds: Int = 8) {
        workoutName = name; workSeconds = work; restSeconds = rest
        totalRounds = rounds; currentRound = 1; secondsElapsed = 0
        phase = .work; isRunning = true
        scheduleTick()
    }

    func pauseResume() {
        isRunning.toggle()
        if isRunning { scheduleTick() } else { timer?.invalidate() }
    }

    func reset() {
        timer?.invalidate(); isRunning = false; secondsElapsed = 0
        currentRound = 1; phase = .work; workoutName = ""
    }

    private func scheduleTick() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func tick() {
        guard isRunning else { return }
        let next = secondsElapsed + 1
        if next >= phaseMax {
            if phase == .work {
                phase = .rest; secondsElapsed = 0
            } else if currentRound >= totalRounds {
                phase = .finished; isRunning = false; timer?.invalidate()
            } else {
                currentRound += 1; phase = .work; secondsElapsed = 0
            }
        } else {
            secondsElapsed = next
        }
    }
}
