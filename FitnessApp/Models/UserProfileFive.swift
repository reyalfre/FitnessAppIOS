//
//  UserProfile.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI

@Model
class UserProfile {
    var name: String
    var age: Int
    var weight: Float
    var height: Int
    var weeklyGoal: Int

    init(name: String, age: Int, weight: Float, height: Int, weeklyGoal: Int) {
        self.name = name
        self.age = age
        self.weight = weight
        self.height = height
        self.weeklyGoal = weeklyGoal
    }

    // Convenience initializer for creating an empty profile the user can fill in
    init() {
        self.name = ""
        self.age = 0
        self.weight = 0
        self.height = 0
        self.weeklyGoal = 0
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
    
    var isEmpty: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        age <= 0 ||
        weight <= 0 ||
        height <= 0 ||
        weeklyGoal <= 0
    }
}