//
//  AchievementsScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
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
