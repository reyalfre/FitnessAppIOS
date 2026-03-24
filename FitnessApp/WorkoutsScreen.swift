//
//  WorkoutsScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

struct WorkoutsScreen: View {
    @Query private var workouts: [WorkoutSession]
    @Environment(\.modelContext) private var context
    @State private var selectedCategory: WorkoutCategory? = nil
    @State private var expandedId: Int? = nil

    private var filtered: [WorkoutSession] {
        guard let cat = selectedCategory else { return workouts }
        return workouts.filter { $0.category == cat }
    }
    private var completedCount: Int { workouts.filter { $0.completed }.count }

    var body: some View {
        ZStack { Color.bgDark.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // ── Header ────────────────────────────
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Training").font(.system(size: 13)).foregroundStyle(Color.textSec).tracking(1)
                        Text("Workouts").font(.system(size: 30, weight: .black)).foregroundStyle(Color.textPri)
                        NeonBadge(text: "\(completedCount) / \(workouts.count) completed today", color: Color.neon)
                    }
                    .padding(.horizontal, 24).padding(.top, 56).padding(.bottom, 16)

                    // ── Category Filter ───────────────────
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            categoryChip(nil)
                            ForEach(WorkoutCategory.allCases, id: \.self) { categoryChip($0) }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 16)

                    // ── Cards ─────────────────────────────
                    VStack(spacing: 12) {
                        ForEach(filtered, id: \.id) { w in
                            WorkoutCard(
                                workout: w,
                                expanded: expandedId == w.id,
                                onToggle: { expandedId = expandedId == w.id ? nil : w.id },
                                onComplete: { complete(w) }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    Spacer(minLength: 16)
                }
            }
        }
    }

    @ViewBuilder
    private func categoryChip(_ cat: WorkoutCategory?) -> some View {
        let selected = cat == selectedCategory
        Text(cat?.rawValue ?? "All")
            .font(.system(size: 13, weight: selected ? .bold : .regular))
            .foregroundStyle(selected ? Color.bgDark : Color.textSec)
            .padding(.horizontal, 16).padding(.vertical, 8)
            .background(selected ? Color.neon : Color.cardDark)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(selected ? Color.neon : Color.ringBg, lineWidth: 1))
            .onTapGesture { withAnimation(.spring(response: 0.3)) { selectedCategory = cat } }
    }

    private func complete(_ w: WorkoutSession) {
        w.completed = true
        if let log = try? context.fetch(FetchDescriptor<DailyLog>()).first {
            log.caloriesBurned = min(log.caloriesBurned + w.caloriesBurned, log.caloriesGoal)
            log.activeMinutes  = min(log.activeMinutes + w.durationMin, log.activeGoalMin + 30)
        }
        checkAchievements()
        try? context.save()
        expandedId = nil
    }

    private func checkAchievements() {
        guard let achievements = try? context.fetch(FetchDescriptor<Achievement>()) else { return }
        let done = workouts.filter { $0.completed }.count + 1
        achievements.forEach { a in
            switch a.id {
            case 1: if done >= 1 { a.unlocked = true; a.progress = 1 }
            case 2:
                a.progress = Float(done) / 3
                if done >= 3 { a.unlocked = true; a.progress = 1 }
            default: break
            }
        }
    }
}

// ══════════════════════════════════════════════════════════
//  WORKOUT CARD
// ══════════════════════════════════════════════════════════

struct WorkoutCard: View {
    let workout: WorkoutSession
    let expanded: Bool
    let onToggle: () -> Void
    let onComplete: () -> Void

    private var isCompleted: Bool { workout.completed }
    private var gradientColors: [Color] { workout.gradient }
    private var headerGradient: LinearGradient {
        LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
    private var actionGradient: LinearGradient {
        LinearGradient(colors: gradientColors, startPoint: .leading, endPoint: .trailing)
    }
    private var chevronName: String { expanded ? "chevron.up" : "chevron.down" }
    private var summaryText: String {
        "\(workout.durationMin) min  •  \(workout.caloriesBurned) kcal  •  \(workout.category.rawValue)"
    }
    private var overlayStroke: Color { isCompleted ? Color.neon.opacity(0.5) : Color.ringBg }
    private var exercises: [ExerciseTemplate] { workout.exercises }

    var body: some View {
        VStack(spacing: 0) {
            // ── Header row ────────────────────────────────
            HStack(spacing: 14) {
                // Gradient icon
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(headerGradient)
                        .frame(width: 52, height: 52)
                    Image(systemName: workout.category.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(workout.name)
                        .font(.system(size: 16, weight: .bold)).foregroundStyle(Color.textPri)
                    Text(summaryText)
                        .font(.system(size: 12)).foregroundStyle(Color.textSec)
                }
                Spacer()

                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.neon).font(.system(size: 22))
                } else {
                    Image(systemName: chevronName)
                        .foregroundStyle(Color.textSec).font(.system(size: 16))
                }
            }
            .padding(16)
            .contentShape(Rectangle())
            .onTapGesture { if !isCompleted { withAnimation(.spring(response: 0.4)) { onToggle() } } }

            // ── Expanded detail ───────────────────────────
            if expanded && !isCompleted {
                Divider().background(Color.ringBg).padding(.horizontal, 16)
                WorkoutExpandedDetail(
                    workout: workout,
                    headerGradient: headerGradient,
                    actionGradient: actionGradient,
                    onComplete: onComplete
                )
                .padding(16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(overlayStroke, lineWidth: 1)
        )
        .animation(.spring(response: 0.4), value: isCompleted)
    }

    private func statChip(_ text: String) -> some View {
        Text(text).font(.system(size: 12)).foregroundStyle(Color.textSec)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct WorkoutExpandedDetail: View {
    let workout: WorkoutSession
    let headerGradient: LinearGradient
    let actionGradient: LinearGradient
    let onComplete: () -> Void

    private var exercises: [ExerciseTemplate] { workout.exercises }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Stat chips
            HStack(spacing: 8) {
                Text("⏱ \(workout.durationMin) min")
                    .font(.system(size: 12)).foregroundStyle(Color.textSec)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                Text("🔥 \(workout.caloriesBurned) kcal")
                    .font(.system(size: 12)).foregroundStyle(Color.textSec)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                if workout.sets > 0 {
                    Text("💪 \(workout.sets)×\(workout.reps)")
                        .font(.system(size: 12)).foregroundStyle(Color.textSec)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Exercise list
            VStack(alignment: .leading, spacing: 8) {
                ForEach(exercises.indices, id: \.self) { i in
                    let ex = exercises[i]
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(headerGradient)
                                .frame(width: 24, height: 24)
                            Text("\(i+1)")
                                .font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                        }
                        Text(ex.name).font(.system(size: 14)).foregroundStyle(Color.textPri)
                    }
                }
            }

            // Start button
            Button(action: onComplete) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                    Text("Start & Complete")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 48)
                .background(actionGradient)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}
