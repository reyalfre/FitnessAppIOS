//
//  TimerScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI

struct TimerScreen: View {
    @Environment(AppViewModel.self) private var vm
    private var state: TimerState { vm.timerState }

    private var phaseColor: Color {
        switch state.phase {
        case .work:     return Color.neon
        case .rest:     return Color.blue
        case .finished: return Color.orange
        }
    }

    private var mm: Int { state.remaining / 60 }
    private var ss: Int { state.remaining % 60 }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            // Background phase glow
            Circle()
                .fill(phaseColor.opacity(0.08))
                .frame(width: 400)
                .blur(radius: 60)
                .animation(.easeInOut(duration: 0.5), value: state.phase)

            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 48)

                    // ── Title ─────────────────────────────
                    Text("HIIT Timer")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Color.textSec).tracking(2)
                    Text(state.workoutName.isEmpty ? "Ready" : state.workoutName)
                        .font(.system(size: 22, weight: .bold)).foregroundStyle(Color.textPri)
                        .padding(.bottom, 24)

                    // ── Round dots ────────────────────────
                    HStack(spacing: 6) {
                        ForEach(1...max(state.totalRounds,1), id: \.self) { i in
                            let done = i < state.currentRound || state.phase == .finished
                            let current = i == state.currentRound
                            Circle()
                                .fill(done ? Color.neon : current ? phaseColor : Color.ringBg)
                                .frame(width: current ? 10 : 8, height: current ? 10 : 8)
                                .animation(.spring(), value: state.currentRound)
                        }
                    }
                    Text("Round \(state.currentRound) / \(state.totalRounds)")
                        .font(.system(size: 13)).foregroundStyle(Color.textSec)
                        .padding(.top, 6).padding(.bottom, 28)

                    // ── Main ring ─────────────────────────
                    ZStack {
                        Circle()
                            .fill(phaseColor.opacity(0.10))
                            .frame(width: 240)
                            .blur(radius: 20)

                        ArcRing(
                            progress: state.progress,
                            size: 260,
                            lineWidth: 20,
                            colors: [phaseColor, phaseColor.opacity(0.5), phaseColor]
                        )
                        .scaleEffect(state.isRunning && state.phase == .work ? 1.03 : 1)
                        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)
                                   .delay(state.isRunning && state.phase == .work ? 0 : 100),
                                   value: state.isRunning)

                        VStack(spacing: 4) {
                            Text(state.phase == .finished ? "DONE!" :
                                 state.phase == .work ? "WORK" : "REST")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(phaseColor)
                                .tracking(3)
                                .animation(.easeInOut, value: state.phase)

                            Text(String(format: "%02d:%02d", mm, ss))
                                .font(.system(size: 58, weight: .black, design: .monospaced))
                                .foregroundStyle(Color.textPri)
                                .contentTransition(.numericText())

                            if state.phase == .finished {
                                NeonBadge(text: "🎉 Great work!", color: Color.orange)
                            }
                        }
                    }
                    .padding(.bottom, 36)

                    // ── Controls ──────────────────────────
                    if state.phase != .finished {
                        HStack(spacing: 20) {
                            controlButton(icon: "arrow.counterclockwise", size: 52) { state.reset() }

                            // Big play/pause
                            Button {
                                if !state.isRunning && state.secondsElapsed == 0 && state.currentRound == 1 {
                                    state.start(name: "HIIT Blast")
                                } else {
                                    state.pauseResume()
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(colors: [Color.neon, Color.blue],
                                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 80, height: 80)
                                    Image(systemName: state.isRunning ? "pause.fill" : "play.fill")
                                        .font(.system(size: 32)).foregroundStyle(Color.bgDark)
                                }
                            }
                            .scaleEffect(state.isRunning ? 0.96 : 1)
                            .animation(.spring(response: 0.2), value: state.isRunning)

                            controlButton(icon: "forward.end.fill", size: 52) {
                                // Skip phase (force tick to end)
                                for _ in 0..<(state.phaseMax - state.secondsElapsed) { state.tick() }
                            }
                        }
                        .padding(.bottom, 36)
                    } else {
                        Button { state.reset() } label: {
                            Text("New Session")
                                .font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                                .frame(width: 200, height: 52)
                                .background(LinearGradient(colors: [Color.orange, Color.pink],
                                                           startPoint: .leading, endPoint: .trailing))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .padding(.bottom, 36)
                    }

                    // ── Presets ───────────────────────────
                    if !state.isRunning && state.secondsElapsed == 0 {
                        Text("Quick Presets")
                            .font(.system(size: 12)).foregroundStyle(Color.textSec).tracking(1)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(TimerPreset.all) { preset in
                                presetCard(preset)
                            }
                        }
                        .padding(.horizontal, 20).padding(.top, 12)
                    }

                    Spacer(minLength: 24)
                }
            }
        }
    }

    private func controlButton(icon: String, size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Circle()
                .fill(Color.cardDark)
                .frame(width: size, height: size)
                .overlay(Circle().stroke(Color.ringBg, lineWidth: 1))
                .overlay(Image(systemName: icon).foregroundStyle(Color.textSec).font(.system(size: 20)))
        }
    }

    private func presetCard(_ preset: TimerPreset) -> some View {
        VStack(spacing: 4) {
            Text(preset.name)
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.textPri)
            Text("\(preset.work)s / \(preset.rest)s")
                .font(.system(size: 11)).foregroundStyle(Color.neon)
            Text("\(preset.rounds) rounds")
                .font(.system(size: 10)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.ringBg, lineWidth: 1))
        .onTapGesture { state.start(name: preset.name, work: preset.work, rest: preset.rest, rounds: preset.rounds) }
    }
}
/*
// ── Expose tick for skip ──────────────────────────────────
extension TimerState {
    func tick() { tickInternal() }
    private func tickInternal() {
        let next = secondsElapsed + 1
        if next >= phaseMax {
            if phase == .work { phase = .rest; secondsElapsed = 0 }
            else if currentRound >= totalRounds { phase = .finished; isRunning = false }
            else { currentRound += 1; phase = .work; secondsElapsed = 0 }
        } else { secondsElapsed = next }
    }
}
*/

// ── Presets ───────────────────────────────────────────────
struct TimerPreset: Identifiable {
    let id = UUID()
    let name: String; let work: Int; let rest: Int; let rounds: Int
    static let all = [
        TimerPreset(name: "Tabata",    work: 20, rest: 10, rounds: 8),
        TimerPreset(name: "Classic",   work: 40, rest: 20, rounds: 8),
        TimerPreset(name: "Endurance", work: 60, rest: 30, rounds: 6),
        TimerPreset(name: "Power",     work: 45, rest: 15, rounds: 10),
    ]
}
