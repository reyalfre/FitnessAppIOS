//
//  DashboardScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

struct DashboardScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(AppViewModel.self) private var vm
    @Query private var profiles: [UserProfile]
    @Query(sort: \DailyLog.date, order: .reverse) private var allLogs: [DailyLog]
    @Query(sort: \CompletedWorkoutLog.date, order: .reverse) private var workoutHistory: [CompletedWorkoutLog]

    private var profile: UserProfile? { profiles.first }
   // private var log: DailyLog? { allLogs.first(where: Calendar.current.isDateInToday) }
    private var log: DailyLog? {
        allLogs.first { log in
            Calendar.current.isDateInToday(log.date)
        }
    }

    // Fallback empty log so UI never crashes
    private var safeLog: DailyLog { log ?? DailyLog() }

    @State private var showStepsSheet   = false
    @State private var showSleepSheet   = false
    @State private var showHeartSheet   = false
    @State private var showMoodPicker   = false

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            Circle().fill(Color.accent.opacity(0.15)).frame(width: 280).offset(x: -80, y: -200).blur(radius: 50)
            Circle().fill(Color.neon.opacity(0.08)).frame(width: 220).offset(x: 120, y: 200).blur(radius: 50)

            ScrollView {
                VStack(spacing: 0) {
                    topBar
                    activityRings
                    quickStats
                    waterTracker
                    weeklyChart
                    todaysGoals
                    moodTracker
                    Spacer(minLength: 16)
                }
            }
        }
        // ── Sheets ─────────────────────────────────────────
        .sheet(isPresented: $showStepsSheet) {
            QuickLogSheet(title: "Log Steps", unit: "steps", icon: "figure.walk", color: Color.orange) { value in
                guard let log else { return }
                log.steps += value
                AppViewModel.checkAchievements(context: context, log: log)
                try? context.save()
            }
        }
        .sheet(isPresented: $showSleepSheet) {
            QuickLogSheet(title: "Log Sleep", unit: "hours", icon: "moon.fill", color: Color.accent, isDecimal: true) { value in
                guard let log else { return }
                log.sleepHours = Float(value)
                AppViewModel.checkAchievements(context: context, log: log)
                try? context.save()
            }
        }
        .sheet(isPresented: $showHeartSheet) {
            QuickLogSheet(title: "Log Heart Rate", unit: "bpm", icon: "heart.fill", color: Color(hex: "FF4D6D")) { value in
                guard let log else { return }
                log.heartRate = value
                try? context.save()
            }
        }
    }

    // ── Top bar ───────────────────────────────────────────
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting).font(.system(size: 13)).foregroundStyle(Color.textSec).tracking(1)
                Text("\(profile?.name ?? "Athlete") 👋")
                    .font(.system(size: 26, weight: .bold)).foregroundStyle(Color.textPri)
            }
            Spacer()
            Button { showMoodPicker.toggle() } label: {
                Text(moodEmoji).font(.system(size: 22))
                    .frame(width: 42, height: 42)
                    .background(Color.cardDark)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.ringBg, lineWidth: 1))
            }
            .popover(isPresented: $showMoodPicker) {
                moodPopover
            }
        }
        .padding(.horizontal, 24).padding(.top, 56).padding(.bottom, 8)
    }

    // ── Mood popover ──────────────────────────────────────
    private var moodPopover: some View {
        HStack(spacing: 14) {
            ForEach([("😩",1),("😕",2),("😐",3),("🙂",4),("😄",5)], id: \.1) { emoji, val in
                Button(emoji) {
                    guard let log else { return }
                    log.mood = val
                    try? context.save()
                    showMoodPicker = false
                }
                .font(.system(size: 28))
            }
        }
        .padding(16)
        .background(Color.cardDark)
        .presentationCompactAdaptation(.popover)
    }

    private var moodEmoji: String {
        switch safeLog.mood {
        case 1: return "😩"; case 2: return "😕"; case 3: return "😐"
        case 4: return "🙂"; case 5: return "😄"; default: return "🫥"
        }
    }

    // ── Double rings ──────────────────────────────────────
    private var activityRings: some View {
        ZStack {
            Circle().fill(Color.neon.opacity(0.05)).frame(width: 230).blur(radius: 20)
            ArcRing(progress: safeLog.caloriePct, size: 220, lineWidth: 20, colors: [Color.neon, Color.blue])
            ArcRing(progress: safeLog.activePct,  size: 168, lineWidth: 13, colors: [Color.accent, Color.pink])
            VStack(spacing: 4) {
                Text("\(Int(safeLog.caloriePct * 100))%")
                    .font(.system(size: 44, weight: .black)).foregroundStyle(Color.textPri)
                Text("Daily Goal")
                    .font(.system(size: 12)).foregroundStyle(Color.textSec).tracking(1.5)
                NeonBadge(text: "\(safeLog.caloriesBurned) / \(safeLog.caloriesGoal) kcal", color: Color.neon)
            }
        }
        .padding(.vertical, 12)
    }

    // ── Quick stats (tappable to log) ─────────────────────
    private var quickStats: some View {
        HStack(spacing: 10) {
            statChip("figure.walk",   "\(safeLog.steps)",                       "Steps",  Color.orange)  .onTapGesture { showStepsSheet = true }
            statChip("heart.fill",    safeLog.heartRate > 0 ? "\(safeLog.heartRate)" : "—", "BPM", Color(hex:"FF4D6D")).onTapGesture { showHeartSheet = true }
            statChip("drop.fill",     "\(safeLog.waterMl)ml",                   "Water",  Color.blue)
            statChip("moon.fill",     safeLog.sleepHours > 0 ? String(format:"%.1fh", safeLog.sleepHours) : "—", "Sleep", Color.accent).onTapGesture { showSleepSheet = true }
        }
        .padding(.horizontal, 20).padding(.bottom, 4)
    }

    private func statChip(_ icon: String, _ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 18)).foregroundStyle(color)
            Text(value).font(.system(size: 13, weight: .bold)).foregroundStyle(Color.textPri)
            Text(label).font(.system(size: 10)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1))
    }

    // ── Water tracker ─────────────────────────────────────
    private var waterTracker: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Hydration")
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(safeLog.waterMl > 0 ? "\(safeLog.waterMl) ml" : "No water yet")
                            .font(.system(size: 28, weight: .bold)).foregroundStyle(Color.textPri)
                        Text("of \(safeLog.waterGoalMl) ml goal")
                            .font(.system(size: 12)).foregroundStyle(Color.textSec)
                    }
                    Spacer()
                    ZStack {
                        ArcRing(progress: safeLog.waterPct, size: 60, lineWidth: 7, colors: [Color.blue, Color(hex:"00D4FF")])
                        Text("\(Int(safeLog.waterPct * 100))%")
                            .font(.system(size: 12, weight: .bold)).foregroundStyle(Color.blue)
                    }
                }
                HStack(spacing: 8) {
                    ForEach([150, 250, 350, 500], id: \.self) { ml in
                        Button("+\(ml)ml") { addWater(ml) }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(safeLog.waterMl < safeLog.waterGoalMl ? Color.blue : Color.textSec)
                            .frame(maxWidth: .infinity).frame(height: 34)
                            .background(Color.ringBg)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(
                                safeLog.waterMl < safeLog.waterGoalMl ? Color.blue.opacity(0.4) : Color.clear, lineWidth: 1))
                            .disabled(safeLog.waterMl >= safeLog.waterGoalMl)
                    }
                }
            }
            .padding(20).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    private func addWater(_ ml: Int) {
        guard let log else { return }
        log.waterMl = min(log.waterMl + ml, log.waterGoalMl)
        context.insert(WaterEntry(amountMl: ml))
        AppViewModel.checkAchievements(context: context, log: log)
        try? context.save()
    }

    // ── Weekly chart (last 7 days from CompletedWorkoutLog) ──
    private var weeklyChart: some View {
        let cal = Calendar.current
        let today = Date()
        // Build 7-day calorie array from completed workout logs
        let dailyCalories: [Int] = (0...6).map { offset in
            let day = cal.date(byAdding: .day, value: -(6 - offset), to: today)!
            return workoutHistory
                .filter { cal.isDate($0.date, inSameDayAs: day) }
                .reduce(0) { $0 + $1.caloriesBurned }
        }
        let days = shortWeekdays()
        let maxVal = max(dailyCalories.max() ?? 1, 1)

        return VStack(spacing: 0) {
            SectionHeader(title: "Weekly Burn", action: "")
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    let todayKcal = dailyCalories.last ?? 0
                    Text("\(todayKcal) kcal today")
                        .font(.system(size: 18, weight: .bold)).foregroundStyle(Color.textPri)
                    let avg = dailyCalories.reduce(0,+) / 7
                    Text("avg \(avg) kcal/day this week")
                        .font(.system(size: 12)).foregroundStyle(Color.textSec)
                }
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(dailyCalories.indices, id: \.self) { i in
                        let pct = CGFloat(dailyCalories[i]) / CGFloat(maxVal)
                        let isToday = i == 6
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 7)
                                .fill(isToday
                                      ? LinearGradient(colors:[Color.neon, Color.blue], startPoint:.top, endPoint:.bottom)
                                      : LinearGradient(colors:[Color.ringBg, Color.ringBg], startPoint:.top, endPoint:.bottom))
                                .frame(maxWidth: .infinity)
                                .frame(height: max(pct * 90, 4))
                                .animation(.easeOut(duration: 0.7).delay(Double(i) * 0.06), value: pct)
                            Text(days[i])
                                .font(.system(size: 11, weight: isToday ? .bold : .regular))
                                .foregroundStyle(isToday ? Color.neon : Color.textSec)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120)
            }
            .padding(20).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    // ── Today's goals ─────────────────────────────────────
    private var todaysGoals: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Today's Goals")
            VStack(spacing: 10) {
                GoalProgressRow(label: "Calories",   current: safeLog.caloriesBurned, total: safeLog.caloriesGoal,  color: Color.orange)
                GoalProgressRow(label: "Active Min", current: safeLog.activeMinutes,  total: safeLog.activeGoalMin, color: Color.neon)
                GoalProgressRow(label: "Hydration",  current: safeLog.waterMl / 100,  total: safeLog.waterGoalMl / 100, color: Color.blue)
                GoalProgressRow(label: "Steps",      current: safeLog.steps / 100,    total: 100,                   color: Color.accent)
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    // ── Mood tracker ──────────────────────────────────────
    private var moodTracker: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Today's Mood")
            HStack(spacing: 10) {
                ForEach([("😩",1),("😕",2),("😐",3),("🙂",4),("😄",5)], id: \.1) { emoji, val in
                    let selected = safeLog.mood == val
                    Button(emoji) {
                        guard let log else { return }
                        log.mood = val
                        try? context.save()
                    }
                    .font(.system(size: selected ? 30 : 24))
                    .frame(maxWidth: .infinity).frame(height: 52)
                    .background(selected ? Color.cardDark : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                        selected ? Color.neon.opacity(0.5) : Color.clear, lineWidth: 1))
                    .scaleEffect(selected ? 1.1 : 1)
                    .animation(.spring(response: 0.3), value: safeLog.mood)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    // ── Helpers ───────────────────────────────────────────
    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 0..<12: return "Good Morning,"
        case 12..<17: return "Good Afternoon,"
        default: return "Good Evening,"
        }
    }

    private func shortWeekdays() -> [String] {
        let cal = Calendar.current
        let today = Date()
        return (0...6).map { offset in
            let d = cal.date(byAdding: .day, value: -(6 - offset), to: today)!
            return cal.shortWeekdaySymbols[cal.component(.weekday, from: d) - 1].prefix(1).uppercased()
        }
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Quick Log Sheet (generic)
// ══════════════════════════════════════════════════════════

struct QuickLogSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let unit: String
    let icon: String
    let color: Color
    var isDecimal: Bool = false
    let onSave: (Int) -> Void

    @State private var input = ""

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            VStack(spacing: 28) {
                Capsule().fill(Color.ringBg).frame(width: 40, height: 4).padding(.top, 8)

                Image(systemName: icon).font(.system(size: 40)).foregroundStyle(color)

                Text(title).font(.system(size: 22, weight: .bold)).foregroundStyle(Color.textPri)

                HStack(alignment: .bottom, spacing: 6) {
                    TextField("0", text: $input)
                        .keyboardType(isDecimal ? .decimalPad : .numberPad)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundStyle(Color.textPri)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 200)
                    Text(unit).font(.system(size: 18)).foregroundStyle(Color.textSec).padding(.bottom, 10)
                }

                Button("Save") {
                    let value = isDecimal
                        ? Int((Double(input) ?? 0) * 10)   // store tenths for sleep
                        : Int(input) ?? 0
                    if value > 0 {
                        onSave(isDecimal ? Int(Double(input) ?? 0) : value)
                    }
                    dismiss()
                }
                .font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(
                    input.isEmpty
                    ? LinearGradient(colors:[Color.ringBg, Color.ringBg], startPoint:.leading, endPoint:.trailing)
                    : LinearGradient(colors:[color, color.opacity(0.7)], startPoint:.leading, endPoint:.trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .disabled(input.isEmpty)
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .presentationDetents([.medium])
    }
}

// Convenience predicate helper
private extension Calendar {
    func isDateInToday(_ date: Date) -> Bool { isDateInToday(date) }
}
