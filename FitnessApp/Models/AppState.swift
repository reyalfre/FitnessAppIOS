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
//  MARK: – SwiftData Models
// ══════════════════════════════════════════════════════════

@Model
final class UserProfile {
    var name: String
    var age: Int
    var weight: Float   // kg
    var height: Int     // cm
    var weeklyGoal: Int // sessions per week

    init(name: String = "", age: Int = 25, weight: Float = 70, height: Int = 170, weeklyGoal: Int = 4) {
        self.name = name
        self.age = age
        self.weight = weight
        self.height = height
        self.weeklyGoal = weeklyGoal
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
    var isOnboarded: Bool { !name.isEmpty }
}

// ── Daily Log — one per calendar day ─────────────────────
@Model
final class DailyLog {
    var date: Date

    // All start at 0; updated by user actions
    var steps: Int
    var caloriesBurned: Int
    var caloriesGoal: Int
    var waterMl: Int
    var waterGoalMl: Int
    var activeMinutes: Int
    var activeGoalMin: Int
    var heartRate: Int       // latest manual or HK reading
    var sleepHours: Float    // last night
    var mood: Int            // 1–5, 0 = not set

    init(date: Date = Date(), caloriesGoal: Int = 2000, waterGoalMl: Int = 3000, activeGoalMin: Int = 60) {
        self.date = Calendar.current.startOfDay(for: date)
        self.steps = 0
        self.caloriesBurned = 0
        self.caloriesGoal = caloriesGoal
        self.waterMl = 0
        self.waterGoalMl = waterGoalMl
        self.activeMinutes = 0
        self.activeGoalMin = activeGoalMin
        self.heartRate = 0
        self.sleepHours = 0
        self.mood = 0
    }

    var caloriePct: Double { caloriesGoal > 0 ? Double(caloriesBurned) / Double(caloriesGoal) : 0 }
    var waterPct: Double   { waterGoalMl  > 0 ? Double(waterMl)        / Double(waterGoalMl)  : 0 }
    var activePct: Double  { activeGoalMin > 0 ? Double(activeMinutes)  / Double(activeGoalMin): 0 }
    var stepsPct: Double   { Double(steps) / 10_000.0 }
}

// ── Workout template (seeded once) ───────────────────────
@Model
final class WorkoutSession {
    var name: String
    var categoryRaw: String
    var durationMin: Int
    var estimatedCalories: Int
    var defaultSets: Int
    var defaultReps: Int
    var gradientStart: String
    var gradientEnd: String

    init(name: String, category: WorkoutCategory, durationMin: Int,
         estimatedCalories: Int, defaultSets: Int = 0, defaultReps: Int = 0,
         gradientStart: String, gradientEnd: String) {
        self.name = name
        self.categoryRaw = category.rawValue
        self.durationMin = durationMin
        self.estimatedCalories = estimatedCalories
        self.defaultSets = defaultSets
        self.defaultReps = defaultReps
        self.gradientStart = gradientStart
        self.gradientEnd = gradientEnd
    }

    var category: WorkoutCategory { WorkoutCategory(rawValue: categoryRaw) ?? .hiit }
    var gradient: [Color] { [Color(hex: gradientStart), Color(hex: gradientEnd)] }

    var exerciseTemplates: [ExerciseTemplate] {
        switch category {
        case .hiit:
            return [.init("Burpees",           sets: 4, reps: 20, restSec: 15),
                    .init("Mountain Climbers",  sets: 4, reps: 30, restSec: 15),
                    .init("Jump Squats",        sets: 4, reps: 15, restSec: 20),
                    .init("High Knees",         sets: 4, reps: 40, restSec: 15)]
        case .strength:
            return [.init("Bench Press",       sets: 4, reps: 12, restSec: 90),
                    .init("Deadlift",           sets: 4, reps: 8,  restSec: 120),
                    .init("Squat",              sets: 4, reps: 10, restSec: 90),
                    .init("Overhead Press",     sets: 3, reps: 12, restSec: 90)]
        case .yoga:
            return [.init("Sun Salutation",    sets: 1, reps: 5,  restSec: 30),
                    .init("Warrior I",          sets: 2, reps: 1,  restSec: 20),
                    .init("Downward Dog",       sets: 3, reps: 1,  restSec: 15),
                    .init("Child's Pose",       sets: 1, reps: 1,  restSec: 60)]
        case .cardio:
            return [.init("Warm-up Run",       sets: 1, reps: 1, restSec: 0),
                    .init("Intervals ×6",       sets: 6, reps: 1, restSec: 60),
                    .init("Cool-down Walk",     sets: 1, reps: 1, restSec: 0)]
        case .mobility:
            return [.init("Hip Circles",       sets: 2, reps: 10, restSec: 20),
                    .init("Shoulder Rolls",     sets: 2, reps: 15, restSec: 15),
                    .init("Spinal Twist",       sets: 2, reps: 8,  restSec: 20),
                    .init("Pigeon Pose",        sets: 2, reps: 1,  restSec: 30)]
        }
    }
}

// Not a @Model — used only in memory during an active workout
struct ExerciseTemplate: Identifiable {
    let id = UUID()
    let name: String
    let sets: Int
    let reps: Int
    let restSec: Int

    init(_ name: String, sets: Int, reps: Int, restSec: Int) {
        self.name = name
        self.sets = sets
        self.reps = reps
        self.restSec = restSec
    }
}

// ── Completed workout log ─────────────────────────────────
@Model
final class CompletedWorkoutLog {
    var date: Date
    var workoutName: String
    var categoryRaw: String
    var durationSec: Int
    var caloriesBurned: Int
    var setLogs: [SetLog]      // Codable value type stored as Data

    init(workoutName: String, category: WorkoutCategory, durationSec: Int, caloriesBurned: Int) {
        self.date = Date()
        self.workoutName = workoutName
        self.categoryRaw = category.rawValue
        self.durationSec = durationSec
        self.caloriesBurned = caloriesBurned
        self.setLogs = []
    }

    var durationFormatted: String { String(format: "%02d:%02d", durationSec / 60, durationSec % 60) }
    var category: WorkoutCategory { WorkoutCategory(rawValue: categoryRaw) ?? .hiit }
}

struct SetLog: Codable, Identifiable {
    let id: UUID
    let exerciseName: String
    let setNumber: Int
    let reps: Int
    let weightKg: Float

    init(exerciseName: String, setNumber: Int, reps: Int, weightKg: Float) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.setNumber = setNumber
        self.reps = reps
        self.weightKg = weightKg
    }
}

// ── Achievement ───────────────────────────────────────────
@Model
final class Achievement {
    var achId: Int          // stable business id
    var title: String
    var desc: String
    var icon: String
    var unlocked: Bool
    var progress: Float     // 0.0 – 1.0

    init(achId: Int, title: String, desc: String, icon: String, unlocked: Bool = false, progress: Float = 0) {
        self.achId = achId
        self.title = title
        self.desc = desc
        self.icon = icon
        self.unlocked = unlocked
        self.progress = progress
    }
}

// ── Water intake entry ────────────────────────────────────
@Model
final class WaterEntry {
    var date: Date
    var amountMl: Int

    init(amountMl: Int) {
        self.date = Date()
        self.amountMl = amountMl
    }
}

// ── Manual step entry ─────────────────────────────────────
@Model
final class StepEntry {
    var date: Date
    var steps: Int

    init(steps: Int) {
        self.date = Date()
        self.steps = steps
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Enums
// ══════════════════════════════════════════════════════════

enum WorkoutCategory: String, CaseIterable {
    case hiit = "HIIT"
    case strength = "Strength"
    case yoga = "Yoga"
    case cardio = "Cardio"
    case mobility = "Mobility"

    var icon: String {
        switch self {
        case .hiit:     return "bolt.fill"
        case .strength: return "dumbbell.fill"
        case .yoga:     return "figure.mind.and.body"
        case .cardio:   return "figure.run"
        case .mobility: return "figure.flexibility"
        }
    }
}

enum TimerPhase { case work, rest, finished }

// ══════════════════════════════════════════════════════════
//  MARK: – Timer State (in-memory)
// ══════════════════════════════════════════════════════════

@Observable
final class TimerState {
    var isRunning = false
    var secondsElapsed = 0
    var workoutName = ""
    var phase: TimerPhase = .work
    var workSeconds = 40
    var restSeconds = 20
    var currentRound = 1
    var totalRounds = 8
    private var timer: Timer?

    var phaseMax: Int    { phase == .work ? workSeconds : restSeconds }
    var progress: Double { phaseMax > 0 ? Double(secondsElapsed) / Double(phaseMax) : 0 }
    var remaining: Int   { max(phaseMax - secondsElapsed, 0) }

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
        timer?.invalidate()
        isRunning = false; secondsElapsed = 0; currentRound = 1
        phase = .work; workoutName = ""
    }

    func tick() {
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

    private func scheduleTick() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Active Workout State (in-memory)
// ══════════════════════════════════════════════════════════

@Observable
final class ActiveWorkoutState {
    var isActive = false
    var workoutName = ""
    var category: WorkoutCategory = .hiit
    var startTime: Date = Date()
    var elapsedSec = 0
    var currentExerciseIdx = 0
    var currentSetIdx = 0
    var setLogs: [SetLog] = []
    var restCountdown = 0
    var isResting = false
    var exercises: [ExerciseTemplate] = []
    private var timer: Timer?
    private var restTimer: Timer?

    var elapsedFormatted: String { String(format: "%02d:%02d", elapsedSec / 60, elapsedSec % 60) }
    var currentExercise: ExerciseTemplate? {
        currentExerciseIdx < exercises.count ? exercises[currentExerciseIdx] : nil
    }
    var isFinished: Bool { currentExerciseIdx >= exercises.count }

    func start(workout: WorkoutSession) {
        workoutName = workout.name
        category = workout.category
        exercises = workout.exerciseTemplates
        startTime = Date(); elapsedSec = 0
        currentExerciseIdx = 0; currentSetIdx = 0
        setLogs = []; isActive = true; isResting = false
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.elapsedSec += 1
        }
    }

    func logSet(reps: Int, weightKg: Float) {
        guard let ex = currentExercise else { return }
        setLogs.append(SetLog(exerciseName: ex.name, setNumber: currentSetIdx + 1,
                              reps: reps, weightKg: weightKg))
        if currentSetIdx + 1 >= ex.sets {
            currentSetIdx = 0; currentExerciseIdx += 1
        } else {
            currentSetIdx += 1
        }
        if ex.restSec > 0 { startRest(seconds: ex.restSec) }
    }

    func startRest(seconds: Int) {
        restCountdown = seconds; isResting = true
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.restCountdown > 0 { self.restCountdown -= 1 }
            else { self.isResting = false; self.restTimer?.invalidate() }
        }
    }

    func skipRest() { isResting = false; restCountdown = 0; restTimer?.invalidate() }

    func finish() { timer?.invalidate(); restTimer?.invalidate(); isActive = false }
}

// ══════════════════════════════════════════════════════════
//  MARK: – App View Model
// ══════════════════════════════════════════════════════════

@Observable
final class AppViewModel {
    var timerState    = TimerState()
    var activeWorkout = ActiveWorkoutState()
    var selectedTab: Int = 0

    // ── Ensure today's DailyLog exists ───────────────────
    // Call this on appear from any screen that needs today's data.
    static func ensureTodayLog(context: ModelContext, profile: UserProfile?) -> DailyLog {
        let start = Calendar.current.startOfDay(for: Date())
        let end   = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        var desc  = FetchDescriptor<DailyLog>(
            predicate: #Predicate { $0.date >= start && $0.date < end }
        )
        desc.fetchLimit = 1
        if let existing = try? context.fetch(desc).first { return existing }

        // ← Usa el peso del perfil para calcular la meta calórica real
        let weight     = Double(profile?.weight ?? 70)
        let height     = Double(profile?.height ?? 170)
        let age        = Double(profile?.age    ?? 25)
        // Harris-Benedict simplificado (hombre, ajusta si quieres)
        let bmr        = 10 * weight + 6.25 * height - 5 * age + 5
        let calorieGoal = Int(bmr * 1.55)   // factor actividad moderada

        let newLog = DailyLog(
            date:          Date(),
            caloriesGoal:  calorieGoal,
            waterGoalMl:   Int(weight * 35),   // 35ml por kg de peso
            activeGoalMin: (profile?.weeklyGoal ?? 4) * 10   // más sesiones = más minutos diarios
        )
        context.insert(newLog)
        try? context.save()
        return newLog
    }

    // ── Seed workout templates and achievements once ──────
    static func seedIfNeeded(context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<WorkoutSession>())) ?? 0
        guard count == 0 else { return }

        let workouts: [WorkoutSession] = [
            .init(name: "HIIT Blast",     category: .hiit,     durationMin: 30, estimatedCalories: 380,                       gradientStart: "FF6B35", gradientEnd: "FF0080"),
            .init(name: "Yoga Flow",      category: .yoga,     durationMin: 45, estimatedCalories: 180,                       gradientStart: "7C3AED", gradientEnd: "3B82F6"),
            .init(name: "Strength Pro",   category: .strength, durationMin: 50, estimatedCalories: 420, defaultSets: 4, defaultReps: 12, gradientStart: "3B82F6", gradientEnd: "00F5A0"),
            .init(name: "Morning Cardio", category: .cardio,   durationMin: 35, estimatedCalories: 310,                       gradientStart: "FF0080", gradientEnd: "FF6B35"),
            .init(name: "Mobility Reset", category: .mobility, durationMin: 25, estimatedCalories: 120,                       gradientStart: "00F5A0", gradientEnd: "3B82F6"),
            .init(name: "Power Lifting",  category: .strength, durationMin: 60, estimatedCalories: 500, defaultSets: 5, defaultReps: 5,  gradientStart: "FF6B35", gradientEnd: "7C3AED"),
        ]
        workouts.forEach { context.insert($0) }

        let achievements: [Achievement] = [
            .init(achId: 1, title: "First Sweat",     desc: "Complete your first workout",   icon: "🏅"),
            .init(achId: 2, title: "Hat Trick",        desc: "Complete 3 workouts",            icon: "🎯"),
            .init(achId: 3, title: "Hydration Hero",   desc: "Hit your daily water goal",      icon: "💧"),
            .init(achId: 4, title: "Early Bird",       desc: "Workout before 8 am",            icon: "🌅"),
            .init(achId: 5, title: "Iron Will",        desc: "7 consecutive active days",      icon: "🔥"),
            .init(achId: 6, title: "10K Club",         desc: "Log 10,000 steps in a day",     icon: "👟"),
            .init(achId: 7, title: "Calorie Crusher",  desc: "Burn your full calorie goal",    icon: "⚡️"),
            .init(achId: 8, title: "Sleep Champion",   desc: "Log 8 h sleep",                  icon: "😴"),
        ]
        achievements.forEach { context.insert($0) }

        try? context.save()
    }

    // ── Check & unlock achievements after any log update ─
    static func checkAchievements(context: ModelContext, log: DailyLog) {
        guard let achievements = try? context.fetch(FetchDescriptor<Achievement>()) else { return }
        let completedLogs = (try? context.fetch(FetchDescriptor<CompletedWorkoutLog>())) ?? []

        for a in achievements {
            switch a.achId {
            case 1: // First workout
                if !completedLogs.isEmpty { a.unlocked = true; a.progress = 1 }
            case 2: // 3 workouts
                let n = Float(completedLogs.count)
                a.progress = min(n / 3, 1); if n >= 3 { a.unlocked = true }
            case 3: // Water goal
                if log.waterMl >= log.waterGoalMl { a.unlocked = true; a.progress = 1 }
                else { a.progress = Float(log.waterMl) / Float(log.waterGoalMl) }
            case 6: // 10K steps
                if log.steps >= 10_000 { a.unlocked = true; a.progress = 1 }
                else { a.progress = Float(log.steps) / 10_000 }
            case 7: // Calorie goal
                if log.caloriesBurned >= log.caloriesGoal { a.unlocked = true; a.progress = 1 }
                else { a.progress = Float(log.caloriesBurned) / Float(log.caloriesGoal) }
            case 8: // Sleep 8h
                if log.sleepHours >= 8 { a.unlocked = true; a.progress = 1 }
                else { a.progress = log.sleepHours / 8 }
            default: break
            }
        }
        try? context.save()
    }
}

// ══════════════════════════════════════════════════════════
//  MARK: – Color helpers & Design Tokens
// ══════════════════════════════════════════════════════════

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var i: UInt64 = 0
        Scanner(string: h).scanHexInt64(&i)
        self.init(
            red:   Double((i >> 16) & 0xFF) / 255,
            green: Double((i >>  8) & 0xFF) / 255,
            blue:  Double( i        & 0xFF) / 255
        )
    }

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
