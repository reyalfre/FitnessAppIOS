//
//  AppState.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//
import Foundation
import SwiftData
import SwiftUI

// ══════════════════════════════════════════════════════════
//  SWIFTDATA MODELS
// ══════════════════════════════════════════════════════════

@Model
class UserProfile {
    var name: String
    var age: Int
    var weight: Float
    var height: Int
    var weeklyGoal: Int

    init(name: String = "Alfre", age: Int = 28, weight: Float = 75, height: Int = 178, weeklyGoal: Int = 5) {
        self.name = name; self.age = age; self.weight = weight
        self.height = height; self.weeklyGoal = weeklyGoal
    }

    var bmi: Float { weight / pow(Float(height) / 100, 2) }
    var bmiLabel: String {
        switch bmi {
        case ..<18.5: return "Underweight"
        case ..<25:   return "Normal ✓"
        case ..<30:   return "Overweight"
        default:      return "Obese"
        }
    }
    var initials: String { String(name.prefix(1)).uppercased() }
}

@Model
class DailyLog {
    var date: Date
    var steps: Int
    var caloriesBurned: Int
    var caloriesGoal: Int
    var waterMl: Int
    var waterGoalMl: Int
    var activeMinutes: Int
    var activeGoalMin: Int
    var heartRate: Int
    var sleepHours: Float

    init() {
        self.date = Calendar.current.startOfDay(for: Date())
        self.steps = 8432; self.caloriesBurned = 1560; self.caloriesGoal = 2000
        self.waterMl = 2100; self.waterGoalMl = 3000
        self.activeMinutes = 47; self.activeGoalMin = 60
        self.heartRate = 72; self.sleepHours = 7.3
    }

    var caloriePct: Double { Double(caloriesBurned) / Double(caloriesGoal) }
    var waterPct: Double   { Double(waterMl) / Double(waterGoalMl) }
    var activePct: Double  { Double(activeMinutes) / Double(activeGoalMin) }
    var stepsPct: Double   { Double(steps) / 10000.0 }
}

@Model
class WorkoutSession {
    var id: Int
    var name: String
    var categoryRaw: String
    var durationMin: Int
    var caloriesBurned: Int
    var sets: Int
    var reps: Int
    var completed: Bool
    var gradientStart: String
    var gradientEnd: String

    init(id: Int, name: String, category: WorkoutCategory, durationMin: Int,
         caloriesBurned: Int, sets: Int = 0, reps: Int = 0,
         gradientStart: String, gradientEnd: String) {
        self.id = id; self.name = name; self.categoryRaw = category.rawValue
        self.durationMin = durationMin; self.caloriesBurned = caloriesBurned
        self.sets = sets; self.reps = reps; self.completed = false
        self.gradientStart = gradientStart; self.gradientEnd = gradientEnd
    }

    var category: WorkoutCategory { WorkoutCategory(rawValue: categoryRaw) ?? .hiit }
    var gradient: [Color] { [Color(hex: gradientStart), Color(hex: gradientEnd)] }
    var exercises: [String] {
        switch category {
        case .hiit:     return ["Burpees", "Mountain Climbers", "Jump Squats", "High Knees"]
        case .strength: return ["Bench Press", "Deadlift", "Squat", "Overhead Press"]
        case .yoga:     return ["Sun Salutation", "Warrior I", "Downward Dog", "Child's Pose"]
        case .cardio:   return ["Warm-up Run", "Intervals ×6", "Cool-down Walk"]
        case .mobility: return ["Hip Circles", "Shoulder Rolls", "Spinal Twist", "Pigeon Pose"]
        }
    }
}

@Model
class Achievement {
    var id: Int
    var title: String
    var desc: String
    var icon: String
    var unlocked: Bool
    var progress: Float

    init(id: Int, title: String, desc: String, icon: String, unlocked: Bool = false, progress: Float = 0) {
        self.id = id; self.title = title; self.desc = desc
        self.icon = icon; self.unlocked = unlocked; self.progress = progress
    }
}

// ══════════════════════════════════════════════════════════
//  ENUMS
// ══════════════════════════════════════════════════════════

enum WorkoutCategory: String, CaseIterable {
    case hiit = "HIIT", strength = "Strength", yoga = "Yoga",
         cardio = "Cardio", mobility = "Mobility"

    var icon: String {
        switch self {
        case .hiit: return "bolt.fill"
        case .strength: return "dumbbell.fill"
        case .yoga: return "figure.mind.and.body"
        case .cardio: return "figure.run"
        case .mobility: return "figure.flexibility"
        }
    }
}

enum TimerPhase { case work, rest, finished }

// ══════════════════════════════════════════════════════════
//  TIMER STATE (in-memory only)
// ══════════════════════════════════════════════════════════

@Observable
class TimerState {
    var isRunning = false
    var secondsElapsed = 0
    var workoutName = ""
    var phase: TimerPhase = .work
    var workSeconds = 40
    var restSeconds = 20
    var currentRound = 1
    var totalRounds = 8
    private var timer: Timer?

    var phaseMax: Int { phase == .work ? workSeconds : restSeconds }
    var progress: Double { phaseMax > 0 ? Double(secondsElapsed) / Double(phaseMax) : 0 }
    var remaining: Int { phaseMax - secondsElapsed }

    func start(name: String, work: Int = 40, rest: Int = 20, rounds: Int = 8) {
        workoutName = name; workSeconds = work; restSeconds = rest
        totalRounds = rounds; currentRound = 1; secondsElapsed = 0
        phase = .work; isRunning = true
        scheduleTick()
    }

    func pauseResume() {
        isRunning.toggle()
        if isRunning { scheduleTick() } else { timer?.invalidate() }
    }

    func reset() {
        timer?.invalidate(); isRunning = false; secondsElapsed = 0
        currentRound = 1; phase = .work; workoutName = ""
    }

    private func scheduleTick() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    func tick() {
        guard isRunning else { return }
        let next = secondsElapsed + 1
        if next >= phaseMax {
            if phase == .work {
                phase = .rest; secondsElapsed = 0
            } else if currentRound >= totalRounds {
                phase = .finished; isRunning = false; timer?.invalidate()
            } else {
                currentRound += 1; phase = .work; secondsElapsed = 0
            }
        } else {
            secondsElapsed = next
        }
    }
}

// ══════════════════════════════════════════════════════════
//  COLOR HELPERS
// ══════════════════════════════════════════════════════════

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8)  & 0xFF) / 255
        let b = Double(int & 0xFF)          / 255
        self.init(red: r, green: g, blue: b)
    }
}

// ══════════════════════════════════════════════════════════
//  DESIGN TOKENS
// ══════════════════════════════════════════════════════════

extension Color {
    static let bgDark      = Color(hex: "0A0A0F")
    static let surfaceDark = Color(hex: "13131A")
    static let cardDark    = Color(hex: "1C1C27")
    static let ringBg      = Color(hex: "252535")
    static let neon        = Color(hex: "00F5A0")
    static let accent      = Color(hex: "7C3AED")
    static let orange      = Color(hex: "FF6B35")
    static let blue        = Color(hex: "3B82F6")
    static let pink        = Color(hex: "FF0080")
    static let textPri     = Color(hex: "F0F0FF")
    static let textSec     = Color(hex: "8888AA")
}
