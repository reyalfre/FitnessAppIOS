//
//  DashboardScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//

import SwiftData
import SwiftUI

struct DashboardScreen: View {
    @Query private var profiles: [UserProfile]
    @Query private var logs: [DailyLog]
    @Environment(\.modelContext) private var context

    private var profile: UserProfile { profiles.first ?? UserProfile() }
    private var log: DailyLog { logs.first ?? DailyLog() }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()

            // Ambient glows
            Circle().fill(Color.accent.opacity(0.18))
                .frame(width: 280).offset(x: -80, y: -200).blur(radius: 40)
            Circle().fill(Color.neon.opacity(0.10))
                .frame(width: 220).offset(x: 120, y: 200).blur(radius: 40)

            ScrollView {
                VStack(spacing: 0) {
                    topBar
                    activityRings
                    quickStats
                    waterTracker
                    weeklyChart
                    todaysGoals
                    Spacer(minLength: 16)
                }
            }
            .onAppear {
                // 🔥 Reset automático si es un nuevo día
                if !Calendar.current.isDate(log.date, inSameDayAs: Date()) {
                    log.date = Calendar.current.startOfDay(for: Date())
                    log.activeMinutes = 0

                    try? context.save()
                }
            }
        }
    }

    // ── Top Bar ───────────────────────────────────────────
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Good Morning,")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.textSec)
                    .tracking(1)
                Text("\(profile.name) 👋")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.textPri)
            }
            Spacer()
            HStack(spacing: 10) {
                iconCircle(systemName: "bell.fill", color: Color.neon)
                iconCircle(systemName: "magnifyingglass", color: Color.textSec)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 56)
        .padding(.bottom, 8)
    }

    private func iconCircle(systemName: String, color: Color) -> some View {
        Circle()
            .fill(Color.cardDark)
            .frame(width: 42, height: 42)
            .overlay(
                Image(systemName: systemName).foregroundStyle(color).font(
                    .system(size: 17)
                )
            )
            .overlay(Circle().stroke(color.opacity(0.3), lineWidth: 1))
    }

    // ── Double Activity Rings ─────────────────────────────
    private var activityRings: some View {
        ZStack {
            // Outer glow
            Circle().fill(Color.neon.opacity(0.06)).frame(width: 230).blur(
                radius: 20
            )

            // Outer ring — Calories
            ArcRing(
                progress: log.caloriePct,
                size: 220,
                lineWidth: 20,
                colors: [Color.neon, Color.blue]
            )

            // Inner ring — Active minutes
            ArcRing(
                progress: log.activePct,
                size: 166,
                lineWidth: 13,
                colors: [Color.accent, Color.pink]
            )

            VStack(spacing: 4) {
                Text("\(Int(log.caloriePct * 100))%")
                    .font(.system(size: 44, weight: .black))
                    .foregroundStyle(Color.textPri)
                Text("Daily Goal")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Color.textSec)
                    .tracking(1.5)
                NeonBadge(
                    text: "\(log.caloriesBurned) / \(log.caloriesGoal) kcal",
                    color: Color.neon
                )
            }
        }
        .padding(.vertical, 12)
    }

    // ── Quick Stats ───────────────────────────────────────
    private var quickStats: some View {
        HStack(spacing: 10) {
            statChip(
                icon: "figure.walk",
                value: "\(log.steps)",
                label: "Steps",
                color: Color.orange
            )
            statChip(
                icon: "heart.fill",
                value: "\(log.heartRate)",
                label: "BPM",
                color: Color(hex: "FF4D6D")
            )
            statChip(
                icon: "drop.fill",
                value: "\(log.waterMl)ml",
                label: "Water",
                color: Color.blue
            )
            statChip(
                icon: "moon.fill",
                value: "\(String(format: "%.1f", log.sleepHours))h",
                label: "Sleep",
                color: Color.accent
            )
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 4)
    }

    private func statChip(
        icon: String,
        value: String,
        label: String,
        color: Color
    ) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon).font(.system(size: 18)).foregroundStyle(
                color
            )
            Text(value).font(.system(size: 13, weight: .bold)).foregroundStyle(
                Color.textPri
            )
            Text(label).font(.system(size: 10)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16).stroke(
                color.opacity(0.2),
                lineWidth: 1
            )
        )
    }

    // ── Water Tracker ─────────────────────────────────────
    private var waterTracker: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Hydration", action: "Track")
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(log.waterMl) ml")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Color.textPri)
                        Text("of \(log.waterGoalMl) ml goal")
                            .font(.system(size: 12)).foregroundStyle(
                                Color.textSec
                            )
                    }
                    Spacer()
                    ZStack {
                        ArcRing(
                            progress: log.waterPct,
                            size: 60,
                            lineWidth: 7,
                            colors: [Color.blue, Color(hex: "00D4FF")]
                        )
                        Text("\(Int(log.waterPct * 100))%")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.blue)
                    }
                }

                HStack(spacing: 8) {
                    ForEach([150, 250, 350, 500], id: \.self) { ml in
                        Button("+\(ml)ml") {
                            if log.waterMl < log.waterGoalMl {
                                log.waterMl = min(
                                    log.waterMl + ml,
                                    log.waterGoalMl
                                )
                                try? context.save()
                            }
                        }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(
                            log.waterMl < log.waterGoalMl
                                ? Color.blue : Color.textSec
                        )
                        .frame(maxWidth: .infinity).frame(height: 34)
                        .background(Color.ringBg)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10).stroke(
                                log.waterMl < log.waterGoalMl
                                    ? Color.blue.opacity(0.4) : Color.clear,
                                lineWidth: 1
                            )
                        )
                    }
                }
            }
            .padding(20)
            .background(Color.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    // ── Weekly Bar Chart ──────────────────────────────────
    private var weeklyChart: some View {
        let data = [1200, 1850, 950, 2100, 1600, 2200, log.caloriesBurned]
        let days = shortWeekdays()
        let maxVal = Double(data.max() ?? 1)
        let todayIdx = 6

        return VStack(spacing: 0) {
            SectionHeader(title: "Weekly Calories", action: "Details")
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(data[todayIdx]) kcal today")
                        .font(.system(size: 18, weight: .bold)).foregroundStyle(
                            Color.textPri
                        )
                    Text("avg \(data.reduce(0,+)/data.count) kcal/day")
                        .font(.system(size: 12)).foregroundStyle(Color.textSec)
                }
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(data.indices, id: \.self) { i in
                        let pct = CGFloat(data[i]) / CGFloat(maxVal)
                        let isToday = i == todayIdx
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 7)
                                .fill(
                                    isToday
                                        ? LinearGradient(
                                            colors: [Color.neon, Color.blue],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                        : LinearGradient(
                                            colors: [
                                                Color.ringBg, Color.ringBg,
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                )
                                .frame(maxWidth: .infinity)
                                .frame(height: pct * 100)
                                .animation(
                                    .easeOut(duration: 0.7).delay(
                                        Double(i) * 0.06
                                    ),
                                    value: pct
                                )
                            Text(days[i])
                                .font(
                                    .system(
                                        size: 11,
                                        weight: isToday ? .bold : .regular
                                    )
                                )
                                .foregroundStyle(
                                    isToday ? Color.neon : Color.textSec
                                )
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 120)
            }
            .padding(20)
            .background(Color.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    // ── Today's Goals ─────────────────────────────────────
    private var todaysGoals: some View {
        VStack(spacing: 0) {
            SectionHeader(title: "Today's Goals")
            VStack(spacing: 10) {
                GoalProgressRow(
                    label: "Calories",
                    current: log.caloriesBurned,
                    total: log.caloriesGoal,
                    color: Color.orange
                )
                GoalProgressRow(
                    label: "Active Min",
                    current: log.activeMinutes,
                    total: log.activeGoalMin,
                    color: Color.neon
                )
                GoalProgressRow(
                    label: "Hydration",
                    current: log.waterMl / 100,
                    total: log.waterGoalMl / 100,
                    color: Color.blue
                )
                GoalProgressRow(
                    label: "Steps",
                    current: log.steps / 100,
                    total: 100,
                    color: Color.accent
                )
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }

    private func shortWeekdays() -> [String] {
        let cal = Calendar.current
        let today = Date()
        return (0...6).map { offset -> String in
            let d = cal.date(byAdding: .day, value: -(6 - offset), to: today)!
            return cal.shortWeekdaySymbols[cal.component(.weekday, from: d) - 1]
                .prefix(1).uppercased()
        }
    }
}
