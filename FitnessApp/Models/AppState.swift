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
