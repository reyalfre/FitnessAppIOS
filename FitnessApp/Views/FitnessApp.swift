//
//  FitnessApp.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

// ══════════════════════════════════════════════════════════
//  APP ENTRY POINT
// ══════════════════════════════════════════════════════════

@main
struct FitnessApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(for: [UserProfile.self, DailyLog.self, WorkoutSession.self, Achievement.self])
        }
    }
}

// ══════════════════════════════════════════════════════════
//  ROOT VIEW  (seeds data + holds ViewModel)
// ══════════════════════════════════════════════════════════

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var vm = AppViewModel()

    var body: some View {
        ContentView()
            .environment(vm)
            .onAppear { AppViewModel.seedIfNeeded(context: context) }
            .preferredColorScheme(.dark)
    }
}

// ══════════════════════════════════════════════════════════
//  CONTENT VIEW  –  Custom Tab Bar
// ══════════════════════════════════════════════════════════

struct ContentView: View {
    @Environment(AppViewModel.self) private var vm

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",       "Home"),
        ("dumbbell.fill",    "Train"),
        ("timer",            "Timer"),
        ("trophy.fill",      "Awards"),
        ("person.fill",      "Profile"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            // ── Screen content ──────────────────────────
            Group {
                switch vm.selectedTab {
                case 0: DashboardScreen()
                case 1: WorkoutsScreen()
                case 2: TimerScreen()
                case 3: AchievementsScreen()
                case 4: ProfileScreen()
                default: DashboardScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 80)

            // ── Tab Bar ──────────────────────────────────
            CustomTabBar(tabs: tabs, selected: vm.selectedTab) { idx in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    vm.selectedTab = idx
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color.bgDark)
    }
}

// ══════════════════════════════════════════════════════════
//  CUSTOM TAB BAR
// ══════════════════════════════════════════════════════════

struct CustomTabBar: View {
    let tabs: [(icon: String, label: String)]
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                let isSelected = i == selected
                Button { onSelect(i) } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            if isSelected {
                                Circle()
                                    .fill(Color.neon.opacity(0.15))
                                    .frame(width: 44, height: 44)
                            }
                            Image(systemName: tabs[i].icon)
                                .font(.system(size: 20, weight: isSelected ? .bold : .regular))
                                .foregroundStyle(isSelected ? Color.neon : Color.textSec)
                                .scaleEffect(isSelected ? 1.15 : 1)
                        }
                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Color.neon : Color.textSec)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .animation(.spring(response: 0.3, dampingFraction: 0.65), value: selected)
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(
            LinearGradient(
                colors: [Color.bgDark.opacity(0), Color.surfaceDark.opacity(0.98)],
                startPoint: .top, endPoint: .bottom
            )
        )
    }
}

// ══════════════════════════════════════════════════════════
//  SHARED UI COMPONENTS
// ══════════════════════════════════════════════════════════

struct NeonBadge: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

struct SectionHeader: View {
    let title: String
    var action: String = ""
    var body: some View {
        HStack {
            Text(title).font(.system(size: 17, weight: .bold)).foregroundStyle(Color.textPri)
            Spacer()
            if !action.isEmpty {
                Text(action).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.neon)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 6)
    }
}

struct GoalProgressRow: View {
    let label: String
    let current: Int
    let total: Int
    let color: Color
    @State private var animated = false

    var pct: Double { Double(current) / Double(total) }

    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(color).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(label).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.textPri)
                    Spacer()
                    Text("\(current) / \(total)").font(.system(size: 11)).foregroundStyle(Color.textSec)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.ringBg).frame(height: 5)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [color, color.opacity(0.6)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(animated ? min(pct, 1) : 0), height: 5)
                            .animation(.easeOut(duration: 0.9), value: animated)
                    }
                }
                .frame(height: 5)
            }
            Text("\(Int(pct * 100))%")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 38, alignment: .trailing)
        }
        .padding(14)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .onAppear { animated = true }
    }
}

// ── Arc Ring ──────────────────────────────────────────────
struct ArcRing: View {
    let progress: Double
    let size: CGFloat
    let lineWidth: CGFloat
    let colors: [Color]
    var trackColor: Color = Color.ringBg

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            Circle()
                .trim(from: 0, to: CGFloat(min(progress, 1)))
                .stroke(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 1.2), value: progress)
        }
        .frame(width: size, height: size)
    }
}