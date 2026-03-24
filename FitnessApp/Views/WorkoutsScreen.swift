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
    @Query(sort: \CompletedWorkoutLog.date, order: .reverse) private var history: [CompletedWorkoutLog]
    @Query(sort: \DailyLog.date, order: .reverse) private var allLogs: [DailyLog]
    @Environment(\.modelContext) private var context
    @Environment(AppViewModel.self) private var vm

    @State private var selectedCategory: WorkoutCategory? = nil
    @State private var expandedId: PersistentIdentifier? = nil
    @State private var activeWorkout: WorkoutSession? = nil

    private var filtered: [WorkoutSession] {
        guard let cat = selectedCategory else { return workouts }
        return workouts.filter { $0.category == cat }
    }

    private var todayLog: DailyLog? {
        allLogs.first(where: { Calendar.current.isDateInToday($0.date) })
    }

    // IDs completed today
    private var completedTodayNames: Set<String> {
        Set(history.filter { Calendar.current.isDateInToday($0.date) }.map { $0.workoutName })
    }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ────────────────────────────
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Training").font(.system(size: 13)).foregroundStyle(Color.textSec).tracking(1)
                        Text("Workouts").font(.system(size: 30, weight: .black)).foregroundStyle(Color.textPri)
                        let doneCount = completedTodayNames.count
                        NeonBadge(text: "\(doneCount) / \(workouts.count) completed today", color: Color.neon)
                    }
                    .padding(.horizontal, 24).padding(.top, 56).padding(.bottom, 16)

                    // ── Category filter ───────────────────
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            categoryChip(nil)
                            ForEach(WorkoutCategory.allCases, id: \.self) { categoryChip($0) }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 16)

                    // ── Workout cards ─────────────────────
                    VStack(spacing: 12) {
                        ForEach(filtered) { w in
                            WorkoutCard(
                                workout: w,
                                completedToday: completedTodayNames.contains(w.name),
                                expanded: expandedId == w.persistentModelID,
                                onToggle: {
                                    withAnimation(.spring(response: 0.4)) {
                                        expandedId = expandedId == w.persistentModelID ? nil : w.persistentModelID
                                    }
                                },
                                onStart: { activeWorkout = w }
                            )
                        }
                    }
                    .padding(.horizontal, 20)

                    // ── History ───────────────────────────
                    if !history.isEmpty {
                        SectionHeader(title: "History", action: "")
                            .padding(.top, 8)
                        VStack(spacing: 8) {
                            ForEach(history.prefix(10)) { log in
                                historyRow(log)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 16)
                }
            }
        }
        .sheet(item: $activeWorkout) { w in
            ActiveWorkoutSheet(workout: w, onFinish: { log in
                saveCompletedWorkout(log, workout: w)
                activeWorkout = nil
            })
            .environment(vm)
        }
    }

    // ── Save completed workout → DB ───────────────────────
    private func saveCompletedWorkout(_ finishedLog: CompletedWorkoutLog, workout: WorkoutSession) {
        context.insert(finishedLog)

        // Update today's DailyLog
        if let today = todayLog {
            today.caloriesBurned  = min(today.caloriesBurned + workout.estimatedCalories, today.caloriesGoal)
            today.activeMinutes  += workout.durationMin
            AppViewModel.checkAchievements(context: context, log: today)
        }
        try? context.save()
    }

    @ViewBuilder
    private func categoryChip(_ cat: WorkoutCategory?) -> some View {
        let sel = cat == selectedCategory
        Text(cat?.rawValue ?? "All")
            .font(.system(size: 13, weight: sel ? .bold : .regular))
            .foregroundStyle(sel ? Color.bgDark : Color.textSec)
            .padding(.horizontal, 16).padding(.vertical, 8)
            .background(sel ? Color.neon : Color.cardDark)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(sel ? Color.neon : Color.ringBg, lineWidth: 1))
            .onTapGesture { withAnimation(.spring(response: 0.3)) { selectedCategory = cat } }
    }

    private func historyRow(_ log: CompletedWorkoutLog) -> some View {
        HStack(spacing: 12) {
            Image(systemName: log.category.icon)
                .foregroundStyle(Color.neon).font(.system(size: 18)).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(log.workoutName).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.textPri)
                Text("\(log.durationFormatted)  •  \(log.caloriesBurned) kcal  •  \(log.date, style: .relative) ago")
                    .font(.system(size: 11)).foregroundStyle(Color.textSec)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.neon.opacity(0.6)).font(.system(size: 18))
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Workout Card
// ══════════════════════════════════════════════════════════

struct WorkoutCard: View {
    let workout: WorkoutSession
    let completedToday: Bool
    let expanded: Bool
    let onToggle: () -> Void
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // ── Header ────────────────────────────────────
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient(colors: workout.gradient,
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 52, height: 52)
                    Image(systemName: workout.category.icon)
                        .font(.system(size: 22, weight: .semibold)).foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(workout.name)
                        .font(.system(size: 16, weight: .bold)).foregroundStyle(Color.textPri)
                    Text("\(workout.durationMin) min  •  ~\(workout.estimatedCalories) kcal  •  \(workout.category.rawValue)")
                        .font(.system(size: 12)).foregroundStyle(Color.textSec)
                }
                Spacer()
                if completedToday {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.neon).font(.system(size: 22))
                } else {
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(Color.textSec).font(.system(size: 16))
                }
            }
            .padding(16)
            .contentShape(Rectangle())
            .onTapGesture { if !completedToday { onToggle() } }

            // ── Expanded ──────────────────────────────────
            if expanded && !completedToday {
                Divider().background(Color.ringBg).padding(.horizontal, 16)
                VStack(alignment: .leading, spacing: 14) {

                    // Stat chips
                    HStack(spacing: 8) {
                        statChip("⏱ \(workout.durationMin) min")
                        statChip("🔥 ~\(workout.estimatedCalories) kcal")
                        if workout.defaultSets > 0 { statChip("💪 \(workout.defaultSets)×\(workout.defaultReps)") }
                    }

                    // Exercise list
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(workout.exerciseTemplates.enumerated()), id: \.0) { i, ex in
                            HStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(LinearGradient(colors: workout.gradient,
                                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 24, height: 24)
                                    Text("\(i+1)").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                                }
                                Text(ex.name).font(.system(size: 14)).foregroundStyle(Color.textPri)
                                Spacer()
                                Text("\(ex.sets)×\(ex.reps)").font(.system(size: 12)).foregroundStyle(Color.textSec)
                                if ex.restSec > 0 {
                                    Text("rest \(ex.restSec)s").font(.system(size: 11)).foregroundStyle(Color.blue)
                                }
                            }
                        }
                    }

                    // Start button
                    Button(action: onStart) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                            Text("Start Workout").font(.system(size: 15, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(LinearGradient(colors: workout.gradient,
                                                    startPoint: .leading, endPoint: .trailing))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22)
            .stroke(completedToday ? Color.neon.opacity(0.5) : Color.ringBg, lineWidth: 1))
        .animation(.spring(response: 0.4), value: completedToday)
    }

    private func statChip(_ text: String) -> some View {
        Text(text).font(.system(size: 12)).foregroundStyle(Color.textSec)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// ── WorkoutSession Identifiable ───────────────────────────
//extension WorkoutSession: Identifiable {}
