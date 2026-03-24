//
//  FitnessApp.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

// ══════════════════════════════════════════════════════════
//  MARK: – App Entry Point
// ══════════════════════════════════════════════════════════

@main
struct FitnessApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(for: [
                    UserProfile.self,
                    DailyLog.self,
                    WorkoutSession.self,
                    Achievement.self,
                    CompletedWorkoutLog.self,
                    WaterEntry.self,
                    StepEntry.self,
                ])
        }
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Root View (routing between onboarding / main app)
// ══════════════════════════════════════════════════════════

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @State private var vm = AppViewModel()
    @State private var onboardingDone = false   // ← estado local explícito

    private var profile: UserProfile? { profiles.first }
    private var needsOnboarding: Bool {
        profiles.isEmpty || !(profiles.first?.isOnboarded ?? false)
    }
/*
    var body: some View {
        Group {
            if needsOnboarding {
                OnboardingView()
                    .environment(vm)
            } else {
                ContentView()
                    .environment(vm)
                    .preferredColorScheme(.dark)
            }
        }
 */ var body: some View {
     Group {
         if onboardingDone || (profiles.first?.isOnboarded == true) {
             ContentView()
                 .environment(vm)
                 .preferredColorScheme(.dark)
         } else {
             OnboardingView(onComplete: {
                 onboardingDone = true        // ← navegación inmediata
             })
             .environment(vm)
         }
     }
     // En RootView, cambia el .onAppear:
     .onAppear {
         AppViewModel.seedIfNeeded(context: context)
         // Pasa el perfil real si ya existe
         _ = AppViewModel.ensureTodayLog(context: context, profile: profiles.first)
     }
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Onboarding
// ══════════════════════════════════════════════════════════

struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    let onComplete: () -> Void          // ← nuevo parámetro

    @State private var page   = 0
    @State private var name   = ""
    @State private var age    = ""
    @State private var weight = ""
    @State private var height = ""
    @State private var goal   = 4

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            // Ambient glow
            Circle().fill(Color.accent.opacity(0.15)).frame(width: 300).blur(radius: 60).offset(x: -80, y: -200)
            Circle().fill(Color.neon.opacity(0.10)).frame(width: 260).blur(radius: 60).offset(x: 100, y: 250)

            VStack(spacing: 0) {
                // Progress dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Color.neon : Color.ringBg)
                            .frame(width: i == page ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.4), value: page)
                    }
                }
                .padding(.top, 60)

                Spacer()

                // Pages
                switch page {
                case 0: welcomePage
                case 1: namePage
                case 2: statsPage
                default: EmptyView()
                }

                Spacer()

                // CTA button
                Button(action: nextPage) {
                    Text(page == 2 ? "Let's Go 💪" : "Continue")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.bgDark)
                        .frame(maxWidth: .infinity).frame(height: 54)
                        .background(
                            canAdvance
                            ? LinearGradient(colors: [Color.neon, Color.blue], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [Color.ringBg, Color.ringBg], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(!canAdvance)
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
        }
    }

    // ── Page 0: Welcome ───────────────────────────────────
    private var welcomePage: some View {
        VStack(spacing: 16) {
            Text("🏋️").font(.system(size: 72))
            Text("Welcome to\nFitTrack")
                .font(.system(size: 34, weight: .black))
                .foregroundStyle(Color.textPri)
                .multilineTextAlignment(.center)
            Text("Track workouts, water, calories\nand build lasting habits.")
                .font(.system(size: 16))
                .foregroundStyle(Color.textSec)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
    }

    // ── Page 1: Name ──────────────────────────────────────
    private var namePage: some View {
        VStack(spacing: 24) {
            Text("What's your name?")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.textPri)
            TextField("Your name", text: $name)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.textPri)
                .multilineTextAlignment(.center)
                .padding(16)
                .background(Color.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(
                    name.isEmpty ? Color.ringBg : Color.neon.opacity(0.6), lineWidth: 1.5))
                .padding(.horizontal, 32)
        }
    }

    // ── Page 2: Stats ─────────────────────────────────────
    private var statsPage: some View {
        VStack(spacing: 20) {
            Text("Tell us about you")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Color.textPri)
            VStack(spacing: 12) {
                onboardField("🎂 Age", "years", $age, .numberPad)
                onboardField("⚖️ Weight", "kg", $weight, .decimalPad)
                onboardField("📏 Height", "cm", $height, .numberPad)
                // Weekly goal stepper
                HStack {
                    Text("🎯 Weekly Goal").font(.system(size: 15)).foregroundStyle(Color.textPri)
                    Spacer()
                    HStack(spacing: 16) {
                        Button { if goal > 1 { goal -= 1 } } label: {
                            Image(systemName: "minus.circle.fill").foregroundStyle(Color.textSec).font(.system(size: 22))
                        }
                        Text("\(goal)×").font(.system(size: 18, weight: .bold)).foregroundStyle(Color.neon).frame(width: 36)
                        Button { if goal < 7 { goal += 1 } } label: {
                            Image(systemName: "plus.circle.fill").foregroundStyle(Color.neon).font(.system(size: 22))
                        }
                    }
                }
                .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 24)
        }
    }

    private func onboardField(_ label: String, _ unit: String, _ binding: Binding<String>, _ kb: UIKeyboardType) -> some View {
        HStack {
            Text(label).font(.system(size: 15)).foregroundStyle(Color.textPri)
            Spacer()
            TextField("0", text: binding)
                .keyboardType(kb)
                .font(.system(size: 16, weight: .semibold)).foregroundStyle(Color.textPri)
                .multilineTextAlignment(.trailing).frame(width: 70)
            Text(unit).font(.system(size: 13)).foregroundStyle(Color.textSec).frame(width: 28)
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var canAdvance: Bool {
        switch page {
        case 0: return true
        case 1: return name.count >= 2
        case 2: return !(age.isEmpty || weight.isEmpty || height.isEmpty)
        default: return false
        }
    }

    private func nextPage() {
        if page < 2 { withAnimation(.spring()) { page += 1 } }
        else { saveProfile() }
    }

    private func saveProfile() {
        let p = UserProfile(
            name: name,
            age: Int(age) ?? 25,
            weight: Float(weight) ?? 70,
            height: Int(height) ?? 170,
            weeklyGoal: goal
        )
        context.insert(p)
            try? context.save()                                    // ← guarda primero el perfil
            _ = AppViewModel.ensureTodayLog(context: context, profile: p)  // ← luego crea el log con datos reales
            try? context.save()                                    // ← guarda el log
            onComplete()
        }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Main Content View (6 tabs)
// ══════════════════════════════════════════════════════════

struct ContentView: View {
    @Environment(AppViewModel.self) private var vm
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @Query private var logs: [DailyLog]

    private var log: DailyLog? { logs.first }
    private var profile: UserProfile? { profiles.first }

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill",    "Home"),
        ("dumbbell.fill", "Train"),
        ("timer",         "Timer"),
        ("trophy.fill",   "Awards"),
        ("person.fill",   "Profile"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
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

            CustomTabBar(tabs: tabs, selected: vm.selectedTab) { i in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    vm.selectedTab = i
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color.bgDark)
        .onAppear {
            // Ensure today's log exists every time the app foregrounds
            _ = AppViewModel.ensureTodayLog(context: context, profile: profile)
        }
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Custom Tab Bar
// ══════════════════════════════════════════════════════════

struct CustomTabBar: View {
    let tabs: [(icon: String, label: String)]
    let selected: Int
    let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                let isSel = i == selected
                Button { onSelect(i) } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            if isSel {
                                Circle()
                                    .fill(Color.neon.opacity(0.15))
                                    .frame(width: 44, height: 44)
                            }
                            Image(systemName: tabs[i].icon)
                                .font(.system(size: 20, weight: isSel ? .bold : .regular))
                                .foregroundStyle(isSel ? Color.neon : Color.textSec)
                                .scaleEffect(isSel ? 1.12 : 1)
                                .animation(.spring(response: 0.3), value: selected)
                        }
                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: isSel ? .semibold : .regular))
                            .foregroundStyle(isSel ? Color.neon : Color.textSec)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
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
//  MARK: – Shared Components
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
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.textPri)
            Spacer()
            if !action.isEmpty {
                Text(action)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.neon)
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

    var pct: Double { total > 0 ? Double(current) / Double(total) : 0 }

    var body: some View {
        HStack(spacing: 12) {
            Circle().fill(color).frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(label)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.textPri)
                    Spacer()
                    Text("\(current) / \(total)")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.textSec)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3).fill(Color.ringBg).frame(height: 5)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(LinearGradient(colors: [color, color.opacity(0.6)],
                                                  startPoint: .leading, endPoint: .trailing))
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
