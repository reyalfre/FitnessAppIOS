//
//  WorkoutSession.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI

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