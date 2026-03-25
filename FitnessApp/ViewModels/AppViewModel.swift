//
//  AppViewModel.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI

@Observable
class AppViewModel {
    var timerState = TimerState()
    var selectedTab: Int = 0

    // Called once on first launch to seed SwiftData
    static func seedIfNeeded(context: ModelContext) {
        let profileCount = (try? context.fetchCount(FetchDescriptor<UserProfile>())) ?? 0
        guard profileCount == 0 else { return }

        context.insert(UserProfile())
        context.insert(DailyLog())

        let workouts: [WorkoutSession] = [
            .init(id: 1, name: "HIIT Blast",     category: .hiit,     durationMin: 30, caloriesBurned: 380, gradientStart: "FF6B35", gradientEnd: "FF0080"),
            .init(id: 2, name: "Yoga Flow",      category: .yoga,     durationMin: 45, caloriesBurned: 180, gradientStart: "7C3AED", gradientEnd: "3B82F6"),
            .init(id: 3, name: "Strength Pro",   category: .strength, durationMin: 50, caloriesBurned: 420, sets: 4, reps: 12, gradientStart: "3B82F6", gradientEnd: "00F5A0"),
            .init(id: 4, name: "Morning Cardio", category: .cardio,   durationMin: 35, caloriesBurned: 310, gradientStart: "FF0080", gradientEnd: "FF6B35"),
            .init(id: 5, name: "Mobility Reset", category: .mobility, durationMin: 25, caloriesBurned: 120, gradientStart: "00F5A0", gradientEnd: "3B82F6"),
            .init(id: 6, name: "Power Lifting",  category: .strength, durationMin: 60, caloriesBurned: 500, sets: 5, reps: 5, gradientStart: "FF6B35", gradientEnd: "7C3AED"),
        ]
        workouts.forEach { context.insert($0) }

        let achievements: [Achievement] = [
            .init(id: 1, title: "First Sweat",    desc: "Complete your first workout",  icon: "\u{1F3C5}"), // 🏅
            .init(id: 2, title: "Hat Trick",      desc: "Complete 3 workouts",           icon: "\u{1F3AF}"), // 🎯
            .init(id: 3, title: "Hydration Hero", desc: "Reach your daily water goal",  icon: "\u{1F4A7}"), // 💧
            .init(id: 4, title: "Early Bird",     desc: "Workout before 8am",            icon: "\u{1F305}"), // 🌅
            .init(id: 5, title: "Iron Will",      desc: "7 consecutive active days",     icon: "\u{1F525}", unlocked: true, progress: 1), // 🔥
            .init(id: 6, title: "10K Club",       desc: "Walk 10,000 steps in a day",   icon: "\u{1F45F}", unlocked: true, progress: 1)  // 👟
        ]
        achievements.forEach { context.insert($0) }

        try? context.save()
    }
}
