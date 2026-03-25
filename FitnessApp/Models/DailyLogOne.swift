//
//  DailyLog.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI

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