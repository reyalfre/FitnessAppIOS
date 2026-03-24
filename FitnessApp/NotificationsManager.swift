//
//  NotificationsManager.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import Foundation
import UserNotifications

// ══════════════════════════════════════════════════════════
//  NOTIFICATIONS MANAGER
// ══════════════════════════════════════════════════════════

@Observable
class NotificationsManager {
    var authorized = false

    func requestAuthorization() async {
        let center = UNUserNotificationCenter.current()
        do {
            authorized = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if authorized { scheduleAll() }
        } catch {}
    }

    func scheduleAll() {
        scheduleWorkoutReminder()
        scheduleWaterReminders()
        scheduleStreakReminder()
        scheduleMidDayCheck()
    }

    // ── Daily workout reminder at 07:30 ───────────────────
    func scheduleWorkoutReminder(hour: Int = 7, minute: Int = 30) {
        let content = UNMutableNotificationContent()
        content.title = "Time to move 💪"
        content.body  = "Your workout is waiting. Let's crush it today!"
        content.sound = .default
        content.badge = 1

        var comps = DateComponents()
        comps.hour = hour; comps.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "workout_reminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ── Water reminders every 2 hours 09-19 ──────────────
    func scheduleWaterReminders() {
        let hours = [9, 11, 13, 15, 17, 19]
        hours.forEach { h in
            let content = UNMutableNotificationContent()
            content.title = "Stay hydrated 💧"
            content.body  = "Time to drink some water. Small habits, big results."
            content.sound = .default

            var comps = DateComponents()
            comps.hour = h; comps.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req = UNNotificationRequest(identifier: "water_\(h)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(req)
        }
    }

    // ── Streak reminder at 21:00 if no workout logged ─────
    func scheduleStreakReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Don't break your streak 🔥"
        content.body  = "You haven't logged a workout today. Just 20 min is enough!"
        content.sound = .default

        var comps = DateComponents()
        comps.hour = 21; comps.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "streak_reminder", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ── Mid-day check-in at 12:00 ─────────────────────────
    func scheduleMidDayCheck() {
        let content = UNMutableNotificationContent()
        content.title = "Midday check-in ☀️"
        content.body  = "How's your energy today? Log your progress!"
        content.sound = .default

        var comps = DateComponents()
        comps.hour = 12; comps.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: "midday_check", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ── One-shot: workout completed ───────────────────────
    func notifyWorkoutCompleted(name: String, calories: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Workout Complete! 🎉"
        content.body  = "\(name) done — \(calories) kcal burned. Amazing work!"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("success.caf"))
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ── One-shot: goal reached ────────────────────────────
    func notifyGoalReached(goal: String) {
        let content = UNMutableNotificationContent()
        content.title = "Goal Reached! 🏆"
        content.body  = "You hit your \(goal) goal for today. Keep it up!"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(req)
    }

    // ── Cancel all ────────────────────────────────────────
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // ── Toggle individual reminders ───────────────────────
    func toggle(identifier: String, enabled: Bool) {
        if !enabled {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        }
    }
}