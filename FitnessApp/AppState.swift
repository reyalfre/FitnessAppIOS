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

@Model class UserProfile {
    var name: String
    var age: Int
    var weight: Float
    var height: Int
    var weeklyGoal: Int
    init(
        name: String = "Alfre",
        age: Int = 28,
        weight: Float = 75,
        height: Int = 178,
        weeklyGoal: Int = 5
    ) {
        self.name = name
        self.age = age
        self.weight = weight
        self.height = height
        self.weeklyGoal = weeklyGoal
    }
    var bmi: Float { weight / pow(Float(height) / 100, 2) }
    var bmiLabel: String {
        switch bmi {
        case ..<18.5: "Underweight"
        case ..<25: "Normal ✓"
        case ..<30: "Overweight"
        default: "Obese"
        }
    }
    var initials: String { String(name.prefix(1)).uppercased() }
}

@Model class DailyLog {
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
    var mood: Int
    var notes: String

    init() {
        self.date = Calendar.current.startOfDay(for: Date())
        steps = 8432
        caloriesBurned = 1560
        caloriesGoal = 2000
        waterMl = 2100
        waterGoalMl = 3000
        activeMinutes = 47
        activeGoalMin = 60
        heartRate = 72
        sleepHours = 7.3
        mood = 4
        notes = ""
    }
    var caloriePct: Double { Double(caloriesBurned) / Double(caloriesGoal) }
    var waterPct: Double { Double(waterMl) / Double(waterGoalMl) }
    var activePct: Double { Double(activeMinutes) / Double(activeGoalMin) }
    var stepsPct: Double { Double(steps) / 10000.0 }
}

@Model class WorkoutSession {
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

    init(
        id: Int,
        name: String,
        category: WorkoutCategory,
        durationMin: Int,
        caloriesBurned: Int,
        sets: Int = 0,
        reps: Int = 0,
        gradientStart: String,
        gradientEnd: String
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.durationMin = durationMin
        self.caloriesBurned = caloriesBurned
        self.sets = sets
        self.reps = reps
        self.completed = false
        self.gradientStart = gradientStart
        self.gradientEnd = gradientEnd
    }
    var category: WorkoutCategory {
        WorkoutCategory(rawValue: categoryRaw) ?? .hiit
    }
    var gradient: [Color] {
        [Color(hex: gradientStart), Color(hex: gradientEnd)]
    }
    var exercises: [ExerciseTemplate] {
        switch category {
        case .hiit:
            return [
                .init("Burpees", sets: 4, reps: 20, restSec: 15),
                .init("Mountain Climbers", sets: 4, reps: 30, restSec: 15),
                .init("Jump Squats", sets: 4, reps: 15, restSec: 20),
                .init("High Knees", sets: 4, reps: 40, restSec: 15),
            ]
        case .strength:
            return [
                .init("Bench Press", sets: 4, reps: 12, restSec: 90),
                .init("Deadlift", sets: 4, reps: 8, restSec: 120),
                .init("Squat", sets: 4, reps: 10, restSec: 90),
                .init("Overhead Press", sets: 3, reps: 12, restSec: 90),
            ]
        case .yoga:
            return [
                .init("Sun Salutation", sets: 1, reps: 5, restSec: 30),
                .init("Warrior I", sets: 2, reps: 1, restSec: 20),
                .init("Downward Dog", sets: 3, reps: 1, restSec: 15),
                .init("Child's Pose", sets: 1, reps: 1, restSec: 60),
            ]
        case .cardio:
            return [
                .init("Warm-up Run", sets: 1, reps: 1, restSec: 0),
                .init("Intervals ×6", sets: 6, reps: 1, restSec: 60),
                .init("Cool-down Walk", sets: 1, reps: 1, restSec: 0),
            ]
        case .mobility:
            return [
                .init("Hip Circles", sets: 2, reps: 10, restSec: 20),
                .init("Shoulder Rolls", sets: 2, reps: 15, restSec: 15),
                .init("Spinal Twist", sets: 2, reps: 8, restSec: 20),
                .init("Pigeon Pose", sets: 2, reps: 1, restSec: 30),
            ]
        }
    }
}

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

@Model class BodyMeasurement {
    var date: Date
    var weight: Float
    var bodyFat: Float
    var chest: Float
    var waist: Float
    var hips: Float
    var bicep: Float
    var thigh: Float
    var notes: String

    init(
        weight: Float = 75,
        bodyFat: Float = 18,
        chest: Float = 100,
        waist: Float = 82,
        hips: Float = 96,
        bicep: Float = 35,
        thigh: Float = 56,
        notes: String = ""
    ) {
        self.date = Date()
        self.weight = weight
        self.bodyFat = bodyFat
        self.chest = chest
        self.waist = waist
        self.hips = hips
        self.bicep = bicep
        self.thigh = thigh
        self.notes = notes
    }
}

@Model class ActiveWorkoutLog {
    var date: Date
    var workoutName: String
    var durationSec: Int
    var totalCalories: Int
    var notes: String
    init(workoutName: String) {
        self.date = Date()
        self.workoutName = workoutName
        self.durationSec = 0
        self.totalCalories = 0
        self.notes = ""
    }
}

@Model class Achievement {
    var id: Int
    var title: String
    var desc: String
    var icon: String
    var unlocked: Bool
    var progress: Float
    init(
        id: Int,
        title: String,
        desc: String,
        icon: String,
        unlocked: Bool = false,
        progress: Float = 0
    ) {
        self.id = id
        self.title = title
        self.desc = desc
        self.icon = icon
        self.unlocked = unlocked
        self.progress = progress
    }
}

// ══════════════════════════════════════════════════════════
//  ENUMS
// ══════════════════════════════════════════════════════════

enum WorkoutCategory: String, CaseIterable {
    case hiit = "HIIT"
    case strength = "Strength"
    case yoga = "Yoga"
    case cardio = "Cardio"
    case mobility = "Mobility"
    var icon: String {
        switch self {
        case .hiit: "bolt.fill"
        case .strength: "dumbbell.fill"
        case .yoga: "figure.mind.and.body"
        case .cardio: "figure.run"
        case .mobility: "figure.flexibility"
        }
    }
}

enum TimerPhase { case work, rest, finished }
enum AppTheme: String, CaseIterable {
    case dark = "Dark"
    case light = "Light"
    case system = "System"
}

// ══════════════════════════════════════════════════════════
//  TIMER STATE
// ══════════════════════════════════════════════════════════

@Observable class TimerState {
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
    var progress: Double {
        phaseMax > 0 ? Double(secondsElapsed) / Double(phaseMax) : 0
    }
    var remaining: Int { max(phaseMax - secondsElapsed, 0) }

    func start(name: String, work: Int = 40, rest: Int = 20, rounds: Int = 8) {
        workoutName = name
        workSeconds = work
        restSeconds = rest
        totalRounds = rounds
        currentRound = 1
        secondsElapsed = 0
        phase = .work
        isRunning = true
        scheduleTick()
    }
    func pauseResume() {
        isRunning.toggle()
        if isRunning { scheduleTick() } else { timer?.invalidate() }
    }
    func reset() {
        timer?.invalidate()
        isRunning = false
        secondsElapsed = 0
        currentRound = 1
        phase = .work
        workoutName = ""
    }
    func tick() {
        let next = secondsElapsed + 1
        if next >= phaseMax {
            if phase == .work {
                phase = .rest
                secondsElapsed = 0
            } else if currentRound >= totalRounds {
                phase = .finished
                isRunning = false
                timer?.invalidate()
            } else {
                currentRound += 1
                phase = .work
                secondsElapsed = 0
            }
        } else {
            secondsElapsed = next
        }
    }
    private func scheduleTick() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {
            [weak self] _ in self?.tick()
        }
    }
}

// ══════════════════════════════════════════════════════════
//  ACTIVE WORKOUT STATE
// ══════════════════════════════════════════════════════════

struct CompletedSet: Codable, Identifiable {
    let id: UUID
    var exerciseName: String
    var setNumber: Int
    var reps: Int
    var weight: Float
    var completed: Bool
    init(
        exerciseName: String,
        setNumber: Int,
        reps: Int,
        weight: Float,
        completed: Bool
    ) {
        self.id = UUID()
        self.exerciseName = exerciseName
        self.setNumber = setNumber
        self.reps = reps
        self.weight = weight
        self.completed = completed
    }
}

@Observable class ActiveWorkoutState {
    var isActive = false
    var workoutName = ""
    var startTime: Date = Date()
    var elapsedSec = 0
    var currentExerciseIdx = 0
    var currentSetIdx = 0
    var completedSets: [CompletedSet] = []
    var restCountdown = 0
    var isResting = false
    var exercises: [ExerciseTemplate] = []
    private var timer: Timer?
    private var restTimer: Timer?

    var elapsedFormatted: String {
        String(format: "%02d:%02d", elapsedSec / 60, elapsedSec % 60)
    }
    var currentExercise: ExerciseTemplate? {
        currentExerciseIdx < exercises.count
            ? exercises[currentExerciseIdx] : nil
    }
    var totalSetsCompleted: Int { completedSets.count }
    var isFinished: Bool { currentExerciseIdx >= exercises.count }

    func start(workout: WorkoutSession) {
        workoutName = workout.name
        exercises = workout.exercises
        startTime = Date()
        elapsedSec = 0
        currentExerciseIdx = 0
        currentSetIdx = 0
        completedSets = []
        isActive = true
        isResting = false
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {
            [weak self] _ in self?.elapsedSec += 1
        }
    }
    func completeSet(reps: Int, weight: Float) {
        guard let ex = currentExercise else { return }
        completedSets.append(
            CompletedSet(
                exerciseName: ex.name,
                setNumber: currentSetIdx + 1,
                reps: reps,
                weight: weight,
                completed: true
            )
        )
        if currentSetIdx + 1 >= ex.sets {
            currentSetIdx = 0
            currentExerciseIdx += 1
        } else {
            currentSetIdx += 1
        }
        if ex.restSec > 0 { startRest(seconds: ex.restSec) }
    }
    func startRest(seconds: Int) {
        restCountdown = seconds
        isResting = true
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) {
            [weak self] _ in
            guard let self else { return }
            if self.restCountdown > 0 {
                self.restCountdown -= 1
            } else {
                self.isResting = false
                self.restTimer?.invalidate()
            }
        }
    }
    func skipRest() {
        isResting = false
        restCountdown = 0
        restTimer?.invalidate()
    }
    func finish() {
        timer?.invalidate()
        restTimer?.invalidate()
        isActive = false
    }
}

// ══════════════════════════════════════════════════════════
//  APP VIEW MODEL
// ══════════════════════════════════════════════════════════

@Observable class AppViewModel {
    var timerState = TimerState()
    var activeWorkout = ActiveWorkoutState()
    var healthKit = HealthKitManager()
    var notifications = NotificationsManager()
    var selectedTab: Int = 0
    var theme: AppTheme = .dark

    func requestPermissions() async {
        await notifications.requestAuthorization()
        await healthKit.requestAuthorization()
    }

    func syncHealthKit(log: DailyLog) async {
        guard healthKit.authorized else { return }
        let (steps, cals, hr, sleep) =
            await healthKit.fetchAll()
        if steps > 0 { log.steps = steps }
        if cals > 0 { log.caloriesBurned = cals }
        if hr > 0 { log.heartRate = hr }
        if sleep > 0 { log.sleepHours = sleep }
    }

    static func seedIfNeeded(context: ModelContext) {
        let count =
            (try? context.fetchCount(FetchDescriptor<UserProfile>())) ?? 0
        guard count == 0 else { return }
        context.insert(UserProfile())
        context.insert(DailyLog())
        let workouts: [WorkoutSession] = [
            .init(
                id: 1,
                name: "HIIT Blast",
                category: .hiit,
                durationMin: 30,
                caloriesBurned: 380,
                gradientStart: "FF6B35",
                gradientEnd: "FF0080"
            ),
            .init(
                id: 2,
                name: "Yoga Flow",
                category: .yoga,
                durationMin: 45,
                caloriesBurned: 180,
                gradientStart: "7C3AED",
                gradientEnd: "3B82F6"
            ),
            .init(
                id: 3,
                name: "Strength Pro",
                category: .strength,
                durationMin: 50,
                caloriesBurned: 420,
                sets: 4,
                reps: 12,
                gradientStart: "3B82F6",
                gradientEnd: "00F5A0"
            ),
            .init(
                id: 4,
                name: "Morning Cardio",
                category: .cardio,
                durationMin: 35,
                caloriesBurned: 310,
                gradientStart: "FF0080",
                gradientEnd: "FF6B35"
            ),
            .init(
                id: 5,
                name: "Mobility Reset",
                category: .mobility,
                durationMin: 25,
                caloriesBurned: 120,
                gradientStart: "00F5A0",
                gradientEnd: "3B82F6"
            ),
            .init(
                id: 6,
                name: "Power Lifting",
                category: .strength,
                durationMin: 60,
                caloriesBurned: 500,
                sets: 5,
                reps: 5,
                gradientStart: "FF6B35",
                gradientEnd: "7C3AED"
            ),
        ]
        workouts.forEach { context.insert($0) }
        for week in 0..<8 {
            let m = BodyMeasurement(
                weight: 76.5 - Float(week) * 0.18,
                bodyFat: 19.5 - Float(week) * 0.2,
                chest: 101,
                waist: 83 - Float(week) * 0.3,
                hips: 97,
                bicep: 34.5 + Float(week) * 0.1,
                thigh: 56
            )
            m.date = Calendar.current.date(
                byAdding: .weekOfYear,
                value: -week,
                to: Date()
            )!
            context.insert(m)
        }
        let achievements: [Achievement] = [
            .init(
                id: 1,
                title: "First Sweat",
                desc: "Complete your first workout",
                icon: "🏅"
            ),
            .init(
                id: 2,
                title: "Hat Trick",
                desc: "Complete 3 workouts",
                icon: "🎯"
            ),
            .init(
                id: 3,
                title: "Hydration Hero",
                desc: "Reach your daily water goal",
                icon: "💧"
            ),
            .init(
                id: 4,
                title: "Early Bird",
                desc: "Workout before 8am",
                icon: "🌅"
            ),
            .init(
                id: 5,
                title: "Iron Will",
                desc: "7 consecutive active days",
                icon: "🔥",
                unlocked: true,
                progress: 1
            ),
            .init(
                id: 6,
                title: "10K Club",
                desc: "Walk 10,000 steps in a day",
                icon: "👟",
                unlocked: true,
                progress: 1
            ),
            .init(
                id: 7,
                title: "Calorie Crusher",
                desc: "Burn 2000 kcal in a week",
                icon: "⚡️"
            ),
            .init(
                id: 8,
                title: "Sleep Champion",
                desc: "Sleep 8h for 5 days",
                icon: "😴"
            ),
        ]
        achievements.forEach { context.insert($0) }
        try? context.save()
    }
}

// ══════════════════════════════════════════════════════════
//  COLOR TOKENS
// ══════════════════════════════════════════════════════════

extension Color {
    init(hex: String) {
        let h = hex.trimmingCharacters(in: .alphanumerics.inverted)
        var i: UInt64 = 0
        Scanner(string: h).scanHexInt64(&i)
        self.init(
            red: Double((i >> 16) & 0xFF) / 255,
            green: Double((i >> 8) & 0xFF) / 255,
            blue: Double(i & 0xFF) / 255
        )
    }
    static let bgDark = Color(hex: "0A0A0F")
    static let surfaceDark = Color(hex: "13131A")
    static let cardDark = Color(hex: "1C1C27")
    static let ringBg = Color(hex: "252535")
    static let neon = Color(hex: "00F5A0")
    static let accent = Color(hex: "7C3AED")
    static let orange = Color(hex: "FF6B35")
    static let blue = Color(hex: "3B82F6")
    static let pink = Color(hex: "FF0080")
    static let textPri = Color(hex: "F0F0FF")
    static let textSec = Color(hex: "8888AA")
}
