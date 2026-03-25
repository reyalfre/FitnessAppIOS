//
//  Achievement.swift
//  FitnessApp
//
//  Created by Equipo 8 on 25/3/26.
//


import Foundation
import SwiftData
import SwiftUI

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