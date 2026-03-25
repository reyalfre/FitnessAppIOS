//
//  AchievementsScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

// ══════════════════════════════════════════════════════════
//  ACHIEVEMENTS SCREEN
// ══════════════════════════════════════════════════════════

struct AchievementsScreen: View {
    @Query private var achievements: [Achievement]

    private var unlocked: Int { achievements.filter { $0.unlocked }.count }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ────────────────────────────
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Progress").font(.system(size: 13)).foregroundStyle(Color.textSec).tracking(1)
                        Text("Achievements").font(.system(size: 30, weight: .black)).foregroundStyle(Color.textPri)
                        NeonBadge(text: "\(unlocked) / \(achievements.count) Unlocked", color: Color.neon)
                    }
                    .padding(.horizontal, 24).padding(.top, 56).padding(.bottom, 20)

                    // ── Streak banner ─────────────────────
                    HStack(spacing: 14) {
                        Text("🔥").font(.system(size: 36))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("7 Day Streak").font(.system(size: 20, weight: .bold)).foregroundStyle(.white)
                            Text("Keep going! Don't break the chain.")
                                .font(.system(size: 13)).foregroundStyle(.white.opacity(0.85))
                        }
                        Spacer()
                    }
                    .padding(20)
                    .background(
                        LinearGradient(colors: [Color.orange.opacity(0.85), Color.pink.opacity(0.85)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 24))
                    .padding(.horizontal, 20).padding(.bottom, 20)

                    // ── Grid ──────────────────────────────
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(achievements, id: \.id) { ach in
                            AchievementCard(ach: ach)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer(minLength: 16)
                }
            }
        }
    }
}

struct AchievementCard: View {
    let ach: Achievement
    @State private var appear = false

    var body: some View {
        VStack(spacing: 8) {
            Text(ach.icon).font(.system(size: 34)).opacity(ach.unlocked ? 1 : 0.3)
            Text(ach.title)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(ach.unlocked ? Color.textPri : Color.textSec)
                .multilineTextAlignment(.center)
            Text(ach.desc)
                .font(.system(size: 11))
                .foregroundStyle(Color.textSec)
                .multilineTextAlignment(.center)

            if !ach.unlocked && ach.progress > 0 {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2).fill(Color.ringBg).frame(height: 4)
                        RoundedRectangle(cornerRadius: 2).fill(Color.accent)
                            .frame(width: geo.size.width * CGFloat(appear ? ach.progress : 0), height: 4)
                            .animation(.easeOut(duration: 0.8), value: appear)
                    }
                }
                .frame(height: 4)
                Text("\(Int(ach.progress * 100))%")
                    .font(.system(size: 10)).foregroundStyle(Color.accent)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.cardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(ach.unlocked ? Color.neon.opacity(0.4) : Color.ringBg, lineWidth: 1)
                )
        )
        .scaleEffect(ach.unlocked ? 1 : 0.96)
        .animation(.spring(response: 0.4), value: ach.unlocked)
        .onAppear { appear = true }
    }
}

struct ProfileScreen: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var context

    @State private var editing = false
    @State private var draftName   = ""
    @State private var draftAge   = ""
    @State private var draftWeight = ""
    @State private var draftHeight = ""
    @State private var draftGoal   = ""

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            Circle().fill(Color.accent.opacity(0.2)).frame(width: 260).offset(y: -200).blur(radius: 50)

            ScrollView {
                VStack(spacing: 20) {
                    Spacer(minLength: 40)

                    // ── Avatar ────────────────────────────
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [Color.accent, Color.blue],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 96, height: 96)
                            Text(profile.initials)
                                .font(.system(size: 40, weight: .bold)).foregroundStyle(.white)
                        }
                        Text(profile.name)
                            .font(.system(size: 24, weight: .bold)).foregroundStyle(Color.textPri)
                        Text("Fitness Enthusiast")
                            .font(.system(size: 14)).foregroundStyle(Color.textSec)
                        NeonBadge(text: "Pro Member 🏆", color: Color.orange)
                    }

                    // ── Stat chips ────────────────────────
                    HStack(spacing: 10) {
                        profileChip("\(Int(profile.weight))kg", "Weight", Color.orange)
                        profileChip("\(profile.height)cm",       "Height", Color.blue)
                        profileChip("\(profile.weeklyGoal)×",    "Weekly",  Color.neon)
                        profileChip("\(profile.age)y",           "Age",    Color.accent)
                    }
                    .padding(.horizontal, 20)

                    // ── BMI Card ──────────────────────────
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BMI Index")
                                .font(.system(size: 12)).foregroundStyle(Color.textSec).tracking(1)
                            Text(String(format: "%.1f", profile.bmi))
                                .font(.system(size: 30, weight: .black)).foregroundStyle(Color.textPri)
                        }
                        Spacer()
                        NeonBadge(text: profile.bmiLabel, color: profile.bmi < 25 ? Color.neon : Color.orange)
                    }
                    .padding(20)
                    .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal, 20)

                    // ── Edit section ──────────────────────
                    VStack(spacing: 0) {
                        HStack {
                            Text("My Info").font(.system(size: 17, weight: .bold)).foregroundStyle(Color.textPri)
                            Spacer()
                            Button(editing ? "Save ✓" : "Edit") {
                                if editing {
                                    if let p = profiles.first {
                                        p.name       = draftName.isEmpty ? p.name : draftName
                                        p.age     = Int(draftAge) ?? p.age
                                        p.weight     = Float(draftWeight) ?? p.weight
                                        p.height     = Int(draftHeight) ?? p.height
                                        p.weeklyGoal = Int(draftGoal)   ?? p.weeklyGoal
                                        try? context.save()
                                    }
                                } else {
                                    draftName   = profile.name
                                    draftWeight = "\(Int(profile.weight))"
                                    draftHeight = "\(profile.height)"
                                    draftGoal   = "\(profile.weeklyGoal)"
                                }
                                editing.toggle()
                            }
                            .font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.neon)
                        }
                        .padding(.horizontal, 20).padding(.vertical, 8)

                        VStack(spacing: 10) {
                            profileRow("Name",        editing ? $draftName   : .constant(profile.name),    editable: editing)
                            profileRow("Age", editing ? $draftAge  : .constant("\(profile.age)"), editable: editing)
                            profileRow("Weight (kg)", editing ? $draftWeight : .constant("\(Int(profile.weight))"), editable: editing)
                            profileRow("Height (cm)", editing ? $draftHeight : .constant("\(profile.height)"),      editable: editing)
                            profileRow("Weekly Goal", editing ? $draftGoal   : .constant("\(profile.weeklyGoal)"),  editable: editing)
                        }
                        .padding(.horizontal, 20)
                    }

                    // ── Settings ──────────────────────────
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Settings")
                            .font(.system(size: 17, weight: .bold)).foregroundStyle(Color.textPri)
                            .padding(.horizontal, 20)

                        ForEach(settingRows, id: \.0) { icon, label, subtitle in
                            HStack(spacing: 14) {
                                Image(systemName: icon).foregroundStyle(Color.accent)
                                    .font(.system(size: 18)).frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(label).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.textPri)
                                    Text(subtitle).font(.system(size: 12)).foregroundStyle(Color.textSec)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(Color.textSec)
                                    .font(.system(size: 14))
                            }
                            .padding(16)
                            .background(Color.cardDark)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.horizontal, 20)
                        }
                    }

                    Spacer(minLength: 16)
                }
            }
        }
    }

    private let settingRows: [(String, String, String)] = [
        ("bell.fill",       "Notifications", "Daily reminders"),
        ("moon.fill",       "Dark Mode",     "Enabled"),
        ("globe",           "Language",      "English"),
        ("lock.shield.fill","Privacy",       "Protected"),
    ]

    private func profileChip(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.system(size: 16, weight: .bold)).foregroundStyle(color)
            Text(label).font(.system(size: 10)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private func profileRow(_ label: String, _ binding: Binding<String>, editable: Bool) -> some View {
        if editable {
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(.system(size: 11)).foregroundStyle(Color.textSec)
                TextField(label, text: binding)
                    .font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.textPri)
                    .padding(12).background(Color.ringBg)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.neon.opacity(0.5), lineWidth: 1))
            }
        } else {
            HStack {
                Text(label).font(.system(size: 14)).foregroundStyle(Color.textSec)
                Spacer()
                Text(binding.wrappedValue).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.textPri)
            }
            .padding(16).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}
