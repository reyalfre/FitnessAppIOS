//
//  HealthKitManager.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import Foundation
import HealthKit
import SwiftData

// ══════════════════════════════════════════════════════════
//  HEALTHKIT MANAGER
// ══════════════════════════════════════════════════════════

@Observable
class HealthKitManager {
    private let store = HKHealthStore()
    var authorized = false
    var errorMessage: String? = nil

    // Types we read
    private let readTypes: Set<HKObjectType> = [
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .heartRate)!,
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.quantityType(forIdentifier: .bodyMass)!,
    ]

    // Types we write
    private let writeTypes: Set<HKSampleType> = [
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
    ]

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    func requestAuthorization() async {
        guard isAvailable else { return }
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
            authorized = true
            await fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // ── Fetch today's steps ───────────────────────────────
    func fetchSteps() async -> Int {
        guard authorized, let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return 0 }
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        return await withCheckedContinuation { cont in
            let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                cont.resume(returning: Int(stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0))
            }
            store.execute(q)
        }
    }

    // ── Fetch active calories ─────────────────────────────
    func fetchCalories() async -> Int {
        guard authorized, let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return 0 }
        let now = Date()
        let start = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now)
        return await withCheckedContinuation { cont in
            let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                cont.resume(returning: Int(stats?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0))
            }
            store.execute(q)
        }
    }

    // ── Fetch latest heart rate ───────────────────────────
    func fetchHeartRate() async -> Int {
        guard authorized, let type = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return 0 }
        var descriptor = HKQueryDescriptor(sampleType: type, predicate: nil)
        return await withCheckedContinuation { cont in
            let q = HKSampleQuery(sampleType: type, predicate: nil, limit: 1,
                                  sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)]) { _, samples, _ in
                let bpm = (samples?.first as? HKQuantitySample)?.quantity.doubleValue(for: HKUnit(from: "count/min")) ?? 0
                cont.resume(returning: Int(bpm))
            }
            store.execute(q)
        }
    }

    // ── Fetch last night sleep ────────────────────────────
    func fetchSleep() async -> Float {
        guard authorized, let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return 0 }
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let start = Calendar.current.startOfDay(for: yesterday)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date())
        return await withCheckedContinuation { cont in
            let q = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit,
                                  sortDescriptors: nil) { _, samples, _ in
                let totalSec = samples?.compactMap { $0 as? HKCategorySample }
                    .filter { $0.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue ||
                              $0.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) } ?? 0
                cont.resume(returning: Float(totalSec / 3600))
            }
            store.execute(q)
        }
    }

    // ── Write calories burned after workout ───────────────
    func saveWorkoutCalories(_ kcal: Int, duration: Int) async {
        guard authorized, let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        let quantity = HKQuantity(unit: .kilocalorie(), doubleValue: Double(kcal))
        let end = Date()
        let start = end.addingTimeInterval(-Double(duration * 60))
        let sample = HKQuantitySample(type: type, quantity: quantity, start: start, end: end)
        try? await store.save(sample)
    }

    // ── Fetch all at once ─────────────────────────────────
    func fetchAll() async -> (steps: Int, calories: Int, hr: Int, sleep: Float) {
        async let s = fetchSteps()
        async let c = fetchCalories()
        async let h = fetchHeartRate()
        async let sl = fetchSleep()
        return await (s, c, h, sl)
    }

    // ── Weekly steps for chart ────────────────────────────
    func fetchWeeklySteps() async -> [Int] {
        guard authorized, let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            return Array(repeating: 0, count: 7)
        }
        var results = [Int]()
        for offset in (0...6).reversed() {
            let cal = Calendar.current
            let day = cal.date(byAdding: .day, value: -offset, to: Date())!
            let start = cal.startOfDay(for: day)
            let end = cal.date(byAdding: .day, value: 1, to: start)!
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
            let val: Int = await withCheckedContinuation { cont in
                let q = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                    cont.resume(returning: Int(stats?.sumQuantity()?.doubleValue(for: .count()) ?? 0))
                }
                store.execute(q)
            }
            results.append(val)
        }
        return results
    }
}
