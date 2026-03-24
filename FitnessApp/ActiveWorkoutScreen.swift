//
//  ActiveWorkoutScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//

import SwiftUI
import SwiftData

// ══════════════════════════════════════════════════════════
//  ACTIVE WORKOUT OVERLAY
//  Shown as a full-screen sheet when a workout is started
// ══════════════════════════════════════════════════════════

struct ActiveWorkoutSheet: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.modelContext) private var context
    let workout: WorkoutSession
    let onFinish: () -> Void

    @State private var pendingReps: [String] = []
    @State private var pendingWeight: [String] = []
    @State private var showFinishAlert = false

    private var state: ActiveWorkoutState { vm.activeWorkout }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()

            if state.isFinished {
                summaryView
            } else {
                workoutView
            }
        }
        .onAppear {
            vm.activeWorkout.start(workout: workout)
            pendingReps   = Array(repeating: "", count: workout.exercises.count)
            pendingWeight = Array(repeating: "", count: workout.exercises.count)
        }
        .alert("Finish Workout?", isPresented: $showFinishAlert) {
            Button("Finish", role: .destructive) { saveAndFinish() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("You have \(state.exercises.count - state.currentExerciseIdx) exercises remaining.") }
    }

    // ── Active workout view ───────────────────────────────
    private var workoutView: some View {
        VStack(spacing: 0) {
            // ── Top bar ───────────────────────────────────
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.workoutName).font(.system(size: 20, weight: .bold)).foregroundStyle(Color.textPri)
                    Text(state.elapsedFormatted).font(.system(size: 13, weight: .medium, design: .monospaced)).foregroundStyle(Color.neon)
                }
                Spacer()
                HStack(spacing: 8) {
                    NeonBadge(text: "\(state.totalSetsCompleted) sets done", color: Color.blue)
                    Button { showFinishAlert = true } label: {
                        Text("Finish").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.orange)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Color.orange.opacity(0.15)).clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)

            // ── Rest countdown overlay ────────────────────
            if state.isResting {
                restBanner
            }

            // ── Exercise list ─────────────────────────────
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(state.exercises.enumerated()), id: \.1.id) { idx, exercise in
                        exerciseCard(exercise, index: idx)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 8)
            }
        }
    }

    // ── Rest banner ───────────────────────────────────────
    private var restBanner: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().stroke(Color.blue.opacity(0.3), lineWidth: 3).frame(width: 50, height: 50)
                Text("\(state.restCountdown)").font(.system(size: 20, weight: .bold, design: .monospaced)).foregroundStyle(Color.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Rest Time").font(.system(size: 15, weight: .bold)).foregroundStyle(Color.textPri)
                Text("Take a breath. Next set coming up!").font(.system(size: 12)).foregroundStyle(Color.textSec)
            }
            Spacer()
            Button("Skip") { state.skipRest() }
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.neon)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(Color.neon.opacity(0.12)).clipShape(Capsule())
        }
        .padding(14)
        .background(Color.blue.opacity(0.08))
        .overlay(Rectangle().frame(height: 1).foregroundStyle(Color.blue.opacity(0.3)), alignment: .bottom)
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.spring(response: 0.4), value: state.isResting)
    }

    // ── Exercise card ─────────────────────────────────────
    private func exerciseCard(_ exercise: ExerciseTemplate, index: Int) -> some View {
        let isCurrent = index == state.currentExerciseIdx
        let isDone    = index < state.currentExerciseIdx

        return VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isDone ? Color.neon : isCurrent ?
                            LinearGradient(colors: workout.gradient, startPoint: .topLeading, endPoint: .bottomTrailing).asColor :
                            Color.ringBg)
                        .frame(width: 30, height: 30)
                    if isDone {
                        Image(systemName: "checkmark").font(.system(size: 14, weight: .bold)).foregroundStyle(Color.bgDark)
                    } else {
                        Text("\(index+1)").font(.system(size: 13, weight: .bold))
                            .foregroundStyle(isCurrent ? .white : Color.textSec)
                    }
                }
                Text(exercise.name)
                    .font(.system(size: 15, weight: isCurrent ? .bold : .regular))
                    .foregroundStyle(isDone ? Color.textSec : Color.textPri)
                Spacer()
                Text("\(exercise.sets) × \(exercise.reps)")
                    .font(.system(size: 12)).foregroundStyle(Color.textSec)
                if exercise.restSec > 0 {
                    Text("rest \(exercise.restSec)s").font(.system(size: 11)).foregroundStyle(Color.blue)
                }
            }

            // Set logger (only for current exercise)
            if isCurrent && !isDone {
                Divider().background(Color.ringBg)
                HStack(spacing: 10) {
                    // Reps field
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reps").font(.system(size: 11)).foregroundStyle(Color.textSec)
                        TextField("\(exercise.reps)", text: Binding(
                            get: { pendingReps[safe: index] ?? "" },
                            set: { if index < pendingReps.count { pendingReps[index] = $0 } }
                        ))
                        .keyboardType(.numberPad)
                        .font(.system(size: 18, weight: .bold)).foregroundStyle(Color.textPri)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Weight field
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Weight (kg)").font(.system(size: 11)).foregroundStyle(Color.textSec)
                        TextField("0", text: Binding(
                            get: { pendingWeight[safe: index] ?? "" },
                            set: { if index < pendingWeight.count { pendingWeight[index] = $0 } }
                        ))
                        .keyboardType(.decimalPad)
                        .font(.system(size: 18, weight: .bold)).foregroundStyle(Color.textPri)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // Log Set button
                    Button {
                        let r = Int(pendingReps[safe:index] ?? "") ?? exercise.reps
                        let w = Float(pendingWeight[safe:index] ?? "") ?? 0
                        state.completeSet(reps: r, weight: w)
                        if index < pendingReps.count { pendingReps[index] = "" }
                    } label: {
                        VStack(spacing: 2) {
                            Image(systemName: "checkmark").font(.system(size: 16, weight: .bold))
                            Text("Set \(state.currentSetIdx+1)").font(.system(size: 10, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(width: 64, height: 64)
                        .background(LinearGradient(colors: workout.gradient, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(state.isResting)
                    .opacity(state.isResting ? 0.4 : 1)
                }

                // Mini set progress dots
                HStack(spacing: 6) {
                    Text("Sets:").font(.system(size: 11)).foregroundStyle(Color.textSec)
                    ForEach(0..<exercise.sets, id: \.self) { s in
                        Circle()
                            .fill(s < state.currentSetIdx ? Color.neon : Color.ringBg)
                            .frame(width: 8, height: 8)
                    }
                }
            }

            // Completed sets summary for this exercise
            let doneSets = state.completedSets.filter { $0.exerciseName == exercise.name }
            if !doneSets.isEmpty {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 6) {
                    ForEach(doneSets) { s in
                        VStack(spacing: 1) {
                            Text("\(s.reps)r").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.neon)
                            if s.weight > 0 {
                                Text("\(String(format:"%.0f",s.weight))kg").font(.system(size: 9)).foregroundStyle(Color.textSec)
                            }
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 5)
                        .background(Color.neon.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }
            }
        }
        .padding(14)
        .background(Color.cardDark.opacity(isCurrent ? 1 : 0.7))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(
            isCurrent ? Color.neon.opacity(0.4) : isDone ? Color.neon.opacity(0.15) : Color.ringBg, lineWidth: 1))
        .animation(.spring(response: 0.4), value: state.currentExerciseIdx)
    }

    // ── Summary view after finishing ──────────────────────
    private var summaryView: some View {
        ScrollView {
            VStack(spacing: 20) {
                Spacer(minLength: 40)
                Text("🎉").font(.system(size: 60))
                Text("Workout Complete!").font(.system(size: 28, weight: .black)).foregroundStyle(Color.textPri)
                Text(state.workoutName).font(.system(size: 16)).foregroundStyle(Color.textSec)

                // Stats
                HStack(spacing: 12) {
                    summaryChip("⏱", state.elapsedFormatted, "Duration")
                    summaryChip("💪", "\(state.totalSetsCompleted)", "Sets Done")
                    summaryChip("🔥", "\(workout.caloriesBurned)", "Calories")
                }
                .padding(.horizontal, 20)

                // Set log
                if !state.completedSets.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Performance").font(.system(size: 16, weight: .bold)).foregroundStyle(Color.textPri)
                        ForEach(state.completedSets) { s in
                            HStack {
                                Text(s.exerciseName).font(.system(size: 13)).foregroundStyle(Color.textSec)
                                Spacer()
                                Text("Set \(s.setNumber) — \(s.reps) reps\(s.weight > 0 ? " @ \(String(format:"%.0f",s.weight))kg" : "")")
                                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.textPri)
                            }
                            .padding(.horizontal, 14).padding(.vertical, 8)
                            .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .padding(.horizontal, 20)
                }

                Button("Save & Close") { saveAndFinish() }
                    .font(.system(size: 16, weight: .bold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 52)
                    .background(LinearGradient(colors: workout.gradient, startPoint: .leading, endPoint: .trailing))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal, 20)

                Spacer(minLength: 16)
            }
        }
    }

    private func summaryChip(_ emoji: String, _ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(emoji).font(.system(size: 24))
            Text(value).font(.system(size: 18, weight: .bold)).foregroundStyle(Color.textPri)
            Text(label).font(.system(size: 11)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 14)
        .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func saveAndFinish() {
        let log = ActiveWorkoutLog(workoutName: workout.name)
        log.durationSec    = state.elapsedSec
        log.totalCalories  = workout.caloriesBurned
        context.insert(log)
        try? context.save()

        // Fire completion notification
        vm.notifications.notifyWorkoutCompleted(name: workout.name, calories: workout.caloriesBurned)

        // Save to HealthKit
        Task { await vm.healthKit.saveWorkoutCalories(workout.caloriesBurned, duration: workout.durationMin) }

        state.finish()
        onFinish()
    }
}

// ── Gradient as Color shim ────────────────────────────────
extension LinearGradient {
    var asColor: Color { Color.neon } // fallback; gradient used directly in ZStack fill
}

// ── Safe array subscript ──────────────────────────────────
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
