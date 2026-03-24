//
//  BodyTrackingScreen.swift
//  FitnessApp
//
//  Created by Equipo 8 on 23/3/26.
//


import SwiftUI
import SwiftData

// ══════════════════════════════════════════════════════════
//  BODY TRACKING SCREEN
// ══════════════════════════════════════════════════════════

struct BodyTrackingScreen: View {
    @Query(sort: \BodyMeasurement.date, order: .forward)
    private var measurements: [BodyMeasurement]
    @Environment(\.modelContext) private var context

    @State private var showAddSheet = false
    @State private var selectedMetric: BodyMetric = .weight

    var body: some View {
        ZStack {
            Color.bgDark.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ────────────────────────────
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Body").font(.system(size: 13)).foregroundStyle(Color.textSec).tracking(1)
                            Text("Measurements").font(.system(size: 28, weight: .black)).foregroundStyle(Color.textPri)
                        }
                        Spacer()
                        Button { showAddSheet = true } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold)).foregroundStyle(Color.bgDark)
                                .frame(width: 42, height: 42)
                                .background(Color.neon).clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, 24).padding(.top, 56).padding(.bottom, 20)

                    // ── Latest snapshot ───────────────────
                    if let latest = measurements.last {
                        latestSnapshot(latest)
                    }

                    // ── Metric selector ───────────────────
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(BodyMetric.allCases, id: \.self) { m in
                                let sel = m == selectedMetric
                                Text(m.label)
                                    .font(.system(size: 13, weight: sel ? .bold : .regular))
                                    .foregroundStyle(sel ? Color.bgDark : Color.textSec)
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .background(sel ? m.color : Color.cardDark)
                                    .clipShape(Capsule())
                                    .onTapGesture { withAnimation(.spring()) { selectedMetric = m } }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 16)

                    // ── Line chart ────────────────────────
                    if measurements.count >= 2 {
                        lineChartCard(for: selectedMetric)
                            .padding(.horizontal, 20).padding(.bottom, 16)
                    }

                    // ── Progress comparison ───────────────
                    if measurements.count >= 2 {
                        progressCard
                            .padding(.horizontal, 20).padding(.bottom, 16)
                    }

                    // ── History list ──────────────────────
                    SectionHeader(title: "History", action: "")
                    VStack(spacing: 10) {
                        ForEach(measurements.reversed(), id: \.date) { m in
                            historyRow(m)
                        }
                    }
                    .padding(.horizontal, 20)
                    Spacer(minLength: 16)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddMeasurementSheet { m in
                context.insert(m)
                try? context.save()
            }
        }
    }

    // ── Latest snapshot ───────────────────────────────────
    private func latestSnapshot(_ m: BodyMeasurement) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
            snapChip("⚖️", "\(String(format:"%.1f",m.weight))", "kg",   Color.orange)
            snapChip("💧", "\(String(format:"%.1f",m.bodyFat))", "%BF", Color.blue)
            snapChip("📏", "\(String(format:"%.0f",m.waist))",   "waist",Color.accent)
            snapChip("💪", "\(String(format:"%.1f",m.bicep))",   "bicep",Color.neon)
        }
        .padding(.horizontal, 20).padding(.bottom, 16)
    }

    private func snapChip(_ emoji: String, _ val: String, _ unit: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(emoji).font(.system(size: 20))
            Text(val).font(.system(size: 16, weight: .bold)).foregroundStyle(color)
            Text(unit).font(.system(size: 10)).foregroundStyle(Color.textSec)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.2), lineWidth: 1))
    }

    // ── Line chart ────────────────────────────────────────
    private func lineChartCard(for metric: BodyMetric) -> some View {
        let values = measurements.map { metric.value(from: $0) }
        let minV = (values.min() ?? 0) * 0.98
        let maxV = (values.max() ?? 1) * 1.02
        let range = maxV - minV

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(metric.label).font(.system(size: 15, weight: .bold)).foregroundStyle(Color.textPri)
                Spacer()
                if let first = values.first, let last = values.last {
                    let diff = last - first
                    let isGood = metric.lowerIsBetter ? diff < 0 : diff > 0
                    NeonBadge(
                        text: "\(diff >= 0 ? "+" : "")\(String(format:"%.1f",diff)) \(metric.unit)",
                        color: isGood ? Color.neon : Color.orange
                    )
                }
            }

            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let step = w / CGFloat(max(values.count - 1, 1))

                ZStack {
                    // Grid lines
                    ForEach(0..<4, id: \.self) { i in
                        let y = h * CGFloat(i) / 3
                        Path { p in p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: w, y: y)) }
                            .stroke(Color.ringBg, lineWidth: 1)
                    }

                    // Fill area
                    Path { p in
                        guard values.count > 1 else { return }
                        let pts = values.enumerated().map { i, v -> CGPoint in
                            CGPoint(x: CGFloat(i) * step,
                                    y: h - (CGFloat(v - minV) / CGFloat(range)) * h)
                        }
                        p.move(to: CGPoint(x: pts[0].x, y: h))
                        pts.forEach { p.addLine(to: $0) }
                        p.addLine(to: CGPoint(x: pts.last!.x, y: h))
                        p.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [metric.color.opacity(0.3), .clear],
                                         startPoint: .top, endPoint: .bottom))

                    // Line
                    Path { p in
                        guard values.count > 1 else { return }
                        values.enumerated().forEach { i, v in
                            let pt = CGPoint(x: CGFloat(i)*step,
                                            y: h - (CGFloat(v-minV)/CGFloat(range))*h)
                            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                        }
                    }
                    .stroke(metric.color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                    // Dots
                    ForEach(values.indices, id: \.self) { i in
                        let x = CGFloat(i) * step
                        let y = h - (CGFloat(values[i] - minV) / CGFloat(range)) * h
                        Circle().fill(metric.color).frame(width: 8, height: 8)
                            .position(x: x, y: y)
                    }
                }
            }
            .frame(height: 120)
        }
        .padding(16)
        .background(Color.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // ── Progress comparison card ───────────────────────────
    private var progressCard: some View {
        guard let first = measurements.first, let last = measurements.last else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: 12) {
                Text("First vs Latest").font(.system(size: 15, weight: .bold)).foregroundStyle(Color.textPri)
                HStack(spacing: 8) {
                    ForEach(BodyMetric.allCases, id: \.self) { m in
                        let f = m.value(from: first); let l = m.value(from: last)
                        let diff = l - f
                        let good = m.lowerIsBetter ? diff < 0 : diff > 0
                        VStack(spacing: 3) {
                            Text(m.label).font(.system(size: 9)).foregroundStyle(Color.textSec)
                            Text("\(diff >= 0 ? "+" : "")\(String(format:"%.1f",diff))")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(diff == 0 ? Color.textSec : good ? Color.neon : Color.orange)
                        }
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .background(Color.ringBg).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(16).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 20))
        )
    }

    // ── History row ───────────────────────────────────────
    private func historyRow(_ m: BodyMeasurement) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(m.date, style: .date).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.textPri)
                Text("\(String(format:"%.1f",m.weight))kg  •  \(String(format:"%.1f",m.bodyFat))% BF  •  waist \(String(format:"%.0f",m.waist))cm")
                    .font(.system(size: 11)).foregroundStyle(Color.textSec)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Color.textSec).font(.system(size: 12))
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// ── Body Metric enum ──────────────────────────────────────
enum BodyMetric: String, CaseIterable {
    case weight, bodyFat, waist, bicep, chest, hips, thigh
    var label: String {
        switch self {
        case .weight: "Weight"; case .bodyFat: "Body Fat"
        case .waist: "Waist"; case .bicep: "Bicep"
        case .chest: "Chest"; case .hips: "Hips"; case .thigh: "Thigh"
        }
    }
    var unit: String {
        switch self { case .bodyFat: "%"; default: "cm" }
    }
    var color: Color {
        switch self {
        case .weight: .orange; case .bodyFat: .blue; case .waist: .accent
        case .bicep: .neon; case .chest: .pink; case .hips: Color(hex:"FACC15"); case .thigh: Color(hex:"A78BFA")
        }
    }
    var lowerIsBetter: Bool {
        switch self { case .weight, .bodyFat, .waist, .hips: true; default: false }
    }
    func value(from m: BodyMeasurement) -> Double {
        switch self {
        case .weight: Double(m.weight); case .bodyFat: Double(m.bodyFat); case .waist: Double(m.waist)
        case .bicep: Double(m.bicep); case .chest: Double(m.chest); case .hips: Double(m.hips); case .thigh: Double(m.thigh)
        }
    }
}

// ══════════════════════════════════════════════════════════
//  ADD MEASUREMENT SHEET
// ══════════════════════════════════════════════════════════

struct AddMeasurementSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (BodyMeasurement) -> Void

    @State private var weight  = "75.0"
    @State private var bodyFat = "18.0"
    @State private var waist   = "82"
    @State private var chest   = "100"
    @State private var hips    = "96"
    @State private var bicep   = "35"
    @State private var thigh   = "56"
    @State private var notes   = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgDark.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        measureField("⚖️ Weight (kg)",   $weight,  .decimalPad)
                        measureField("💧 Body Fat (%)",  $bodyFat, .decimalPad)
                        measureField("📏 Waist (cm)",    $waist,   .decimalPad)
                        measureField("🤲 Chest (cm)",    $chest,   .decimalPad)
                        measureField("🍑 Hips (cm)",     $hips,    .decimalPad)
                        measureField("💪 Bicep (cm)",    $bicep,   .decimalPad)
                        measureField("🦵 Thigh (cm)",    $thigh,   .decimalPad)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes").font(.system(size: 13)).foregroundStyle(Color.textSec)
                            TextField("Optional notes...", text: $notes, axis: .vertical)
                                .font(.system(size: 14)).foregroundStyle(Color.textPri)
                                .padding(12).background(Color.cardDark)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .lineLimit(3)
                        }
                        Spacer(minLength: 16)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundStyle(Color.textSec)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let m = BodyMeasurement(
                            weight:  Float(weight)  ?? 75,
                            bodyFat: Float(bodyFat) ?? 18,
                            chest:   Float(chest)   ?? 100,
                            waist:   Float(waist)   ?? 82,
                            hips:    Float(hips)    ?? 96,
                            bicep:   Float(bicep)   ?? 35,
                            thigh:   Float(thigh)   ?? 56,
                            notes:   notes
                        )
                        onSave(m); dismiss()
                    }
                    .font(.system(size: 15, weight: .bold)).foregroundStyle(Color.neon)
                }
            }
        }
        .presentationDetents([.large])
    }

    private func measureField(_ label: String, _ binding: Binding<String>, _ kbType: UIKeyboardType) -> some View {
        HStack {
            Text(label).font(.system(size: 14)).foregroundStyle(Color.textPri)
            Spacer()
            TextField("0", text: binding)
                .keyboardType(kbType)
                .font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.textPri)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
        }
        .padding(14).background(Color.cardDark).clipShape(RoundedRectangle(cornerRadius: 14))
    }
}