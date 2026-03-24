//
//  FitnessApp.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

@main
struct FitnessApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(for: [
                    UserProfile.self, DailyLog.self, WorkoutSession.self,
                    Achievement.self, BodyMeasurement.self, ActiveWorkoutLog.self
                ])
        }
    }
}

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var vm = AppViewModel()
    @State private var showPermissionsSheet = false

    var body: some View {
        ContentView()
            .environment(vm)
            .preferredColorScheme(vm.theme == .dark ? .dark : vm.theme == .light ? .light : nil)
            .onAppear {
                AppViewModel.seedIfNeeded(context: context)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { showPermissionsSheet = true }
            }
            .sheet(isPresented: $showPermissionsSheet) {
                PermissionsSheet(vm: vm).presentationDetents([.medium])
            }
    }
}

// ── Permissions sheet ─────────────────────────────────────
struct PermissionsSheet: View {
    @Environment(\.dismiss) private var dismiss
    let vm: AppViewModel
    @State private var done = false

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("Enable Features").font(.system(size: 24, weight: .bold)).foregroundStyle(Color.textPri)
                Text("Allow access for the best experience").font(.system(size: 14)).foregroundStyle(Color.textSec)
                VStack(spacing: 12) {
                    permRow("heart.fill", Color(hex:"FF4D6D"), "Apple Health", "Sync steps, calories and heart rate")
                    permRow("bell.fill",  Color.neon,          "Notifications", "Workout reminders and hydration alerts")
                }
                .padding(.horizontal, 24)
                if done {
                    NeonBadge(text: "All set! ✓", color: Color.neon)
                    closeButton("Let's Go 💪") { dismiss() }
                } else {
                    closeButton("Enable All") {
                        Task { await vm.requestPermissions(); done = true }
                    }
                    Button("Skip") { dismiss() }.font(.system(size: 14)).foregroundStyle(Color.textSec)
                }
            }
            .padding(.vertical, 32)
        }
    }

    private func permRow(_ icon: String, _ color: Color, _ title: String, _ sub: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).foregroundStyle(color).font(.system(size: 22)).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.textPri)
                Text(sub).font(.system(size: 12)).foregroundStyle(Color.textSec)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.neon.opacity(0.4)).font(.system(size: 20))
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func closeButton(_ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label).font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(LinearGradient(colors:[Color.neon, Color.blue], startPoint:.leading, endPoint:.trailing))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .padding(.horizontal, 24)
    }
}

// ── Content View ──────────────────────────────────────────
struct ContentView: View {
    @Environment(AppViewModel.self) private var vm
    @Query private var logs: [DailyLog]
    private var log: DailyLog? { logs.first }

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill","Home"), ("dumbbell.fill","Train"), ("timer","Timer"),
        ("ruler.fill","Body"), ("trophy.fill","Awards"), ("person.fill","Profile"),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch vm.selectedTab {
                case 0: DashboardScreen()
                case 1: WorkoutsScreen()
                case 2: TimerScreen()
                case 3: BodyTrackingScreen()
                case 4: AchievementsScreen()
                case 5: ProfileScreen()
                default: DashboardScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 80)

            if vm.healthKit.authorized {
                VStack {
                    HStack(spacing: 6) {
                        Image(systemName:"heart.fill").foregroundStyle(Color(hex:"FF4D6D")).font(.system(size:11))
                        Text("Synced with Apple Health").font(.system(size:11, weight:.medium)).foregroundStyle(Color.textSec)
                    }
                    .padding(.horizontal,12).padding(.vertical,5)
                    .background(Color.cardDark.opacity(0.9)).clipShape(Capsule())
                    Spacer()
                }
                .padding(.top, 52)
                .allowsHitTesting(false)
            }

            CustomTabBar(tabs: tabs, selected: vm.selectedTab) { i in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { vm.selectedTab = i }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .background(Color.bgDark)
        .task { if let log { await vm.syncHealthKit(log: log) } }
    }
}

// ── Tab bar ───────────────────────────────────────────────
struct CustomTabBar: View {
    let tabs: [(icon: String, label: String)]
    let selected: Int; let onSelect: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { i in
                let isSel = i == selected
                Button { onSelect(i) } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            if isSel { Circle().fill(Color.neon.opacity(0.15)).frame(width: 44, height: 44) }
                            Image(systemName: tabs[i].icon)
                                .font(.system(size: 19, weight: isSel ? .bold : .regular))
                                .foregroundStyle(isSel ? Color.neon : Color.textSec)
                                .scaleEffect(isSel ? 1.12 : 1)
                        }
                        Text(tabs[i].label).font(.system(size: 9, weight: isSel ? .semibold : .regular))
                            .foregroundStyle(isSel ? Color.neon : Color.textSec)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .animation(.spring(response: 0.3, dampingFraction: 0.65), value: selected)
            }
        }
        .padding(.horizontal, 4).padding(.top, 10).padding(.bottom, 28)
        .background(LinearGradient(colors:[Color.bgDark.opacity(0), Color.surfaceDark.opacity(0.98)],
                                   startPoint:.top, endPoint:.bottom))
    }
}

// ── Shared components ─────────────────────────────────────
struct NeonBadge: View {
    let text: String; let color: Color
    var body: some View {
        Text(text).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
            .padding(.horizontal, 12).padding(.vertical, 5)
            .background(color.opacity(0.15)).clipShape(Capsule())
    }
}

struct SectionHeader: View {
    let title: String; var action: String = ""
    var body: some View {
        HStack {
            Text(title).font(.system(size: 17, weight: .bold)).foregroundStyle(Color.textPri)
            Spacer()
            if !action.isEmpty { Text(action).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.neon) }
        }
        .padding(.horizontal, 20).padding(.vertical, 6)
    }
}

struct GoalProgressRow: View {
    let label: String; let current: Int; let total: Int; let color: Color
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
                            .fill(LinearGradient(colors:[color, color.opacity(0.6)], startPoint:.leading, endPoint:.trailing))
                            .frame(width: geo.size.width * CGFloat(animated ? min(pct,1) : 0), height: 5)
                            .animation(.easeOut(duration: 0.9), value: animated)
                    }
                }.frame(height: 5)
            }
            Text("\(Int(pct*100))%").font(.system(size:13, weight:.bold)).foregroundStyle(color).frame(width:38, alignment:.trailing)
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
        .onAppear { animated = true }
    }
}

struct ArcRing: View {
    let progress: Double; let size: CGFloat; let lineWidth: CGFloat
    let colors: [Color]; var trackColor: Color = Color.ringBg
    var body: some View {
        ZStack {
            Circle().stroke(trackColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            Circle().trim(from: 0, to: CGFloat(min(progress, 1)))
                .stroke(LinearGradient(colors:colors, startPoint:.topLeading, endPoint:.bottomTrailing),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 1.2), value: progress)
        }
        .frame(width: size, height: size)
    }
}
