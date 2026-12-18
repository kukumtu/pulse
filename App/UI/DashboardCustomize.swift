import SwiftUI

// MARK: - Dashboard-Module

/// Die anpassbaren Karten der Heute-Seite. Reihenfolge und Sichtbarkeit
/// werden in den Einstellungen persistiert.
enum DashboardModule: String, CaseIterable, Codable, Identifiable {
    case overview
    case recovery
    case recoveryInputs
    case age
    case sleep
    case sleepStages
    case strain
    case workouts
    case steps
    case health
    case journal

    var id: String { rawValue }

    func title(_ lang: PulseLanguage) -> String {
        switch (self, lang) {
        case (.overview, .de): return "Tages-Übersicht"
        case (.overview, .en): return "Daily overview"
        case (.recovery, _): return "Recovery"
        case (.recoveryInputs, .de): return "Recovery-Werte"
        case (.recoveryInputs, .en): return "Recovery inputs"
        case (.age, .de): return "Pulse Alter"
        case (.age, .en): return "Pulse Age"
        case (.sleep, .de): return "Schlaf"
        case (.sleep, .en): return "Sleep"
        case (.sleepStages, .de): return "Schlafphasen"
        case (.sleepStages, .en): return "Sleep stages"
        case (.strain, .de): return "Tagesbelastung"
        case (.strain, .en): return "Daily strain"
        case (.workouts, .de): return "Sport"
        case (.workouts, .en): return "Workouts"
        case (.steps, .de): return "Schritte"
        case (.steps, .en): return "Steps"
        case (.health, .de): return "Health-Monitor"
        case (.health, .en): return "Health monitor"
        case (.journal, _): return "Journal"
        }
    }

    var symbol: String {
        switch self {
        case .overview: return "circle.circle"
        case .recovery: return "arrow.clockwise.heart"
        case .recoveryInputs: return "waveform.path.ecg"
        case .age: return "person.text.rectangle"
        case .sleep: return "bed.double"
        case .sleepStages: return "chart.bar.fill"
        case .strain: return "flame"
        case .workouts: return "figure.run"
        case .steps: return "shoeprints.fill"
        case .health: return "heart.text.square"
        case .journal: return "checklist"
        }
    }

    var accent: Color {
        switch self {
        case .overview: return Theme.textPrimary
        case .recovery: return Theme.green
        case .recoveryInputs: return Theme.green
        case .age: return Theme.teal
        case .sleep: return Theme.sleepPurple
        case .sleepStages: return Theme.sleepPurple
        case .strain: return Theme.strainBlue
        case .workouts: return Theme.strainBlue
        case .steps: return Theme.green
        case .health: return Theme.green
        case .journal: return Theme.green
        }
    }
}

// MARK: - Anpassen-Sheet

/// Reihenfolge per Drag ändern, Sichtbarkeit per Toggle.
struct DashboardCustomizeSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                List {
                    Section {
                        ForEach(model.moduleOrder) { module in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(module.accent.opacity(0.14))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: module.symbol)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(module.accent)
                                }
                                Text(module.title(model.language).uppercased())
                                    .font(Theme.label(11, .bold))
                                    .kerning(0.8)
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Toggle("", isOn: Binding(
                                    get: { !model.hiddenModules.contains(module) },
                                    set: { model.setModule(module, visible: $0) }
                                ))
                                .labelsHidden()
                                .tint(Theme.green)
                            }
                            .listRowBackground(Theme.card)
                            .listRowSeparatorTint(Theme.hairline)
                        }
                        .onMove { from, to in
                            model.moveModules(from: from, to: to)
                        }
                    } footer: {
                        Text(model.loc("Ziehen zum Sortieren, Schalter zum Ein-/Ausblenden. Gilt für die Heute-Seite.", "Drag to reorder, toggle to show/hide. Applies to the Today page."))
                    }
                }
                .environment(\.editMode, .constant(.active))
                .scrollContentBackground(.hidden)
                .background(Theme.bg)
            }
            .navigationTitle(model.loc("Heute anpassen", "Customize Today"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.bg, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(model.loc("Fertig", "Done")) { dismiss() }
                        .font(Theme.label(11, .heavy))
                        .foregroundStyle(Theme.green)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Recovery-Werte (HRV, Ruhepuls, Atemfrequenz)

struct RecoveryInputsCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationLink {
            RecoveryDetailView()
        } label: {
            SectionCard("Recovery inputs", accent: Theme.green) {
                if let record = model.selectedRecord, hasAnyValue(record) {
                    let recovery = model.recovery(for: model.selectedDayKey)
                    let details = componentDetails(recovery)
                    VStack(spacing: 12) {
                        HStack(alignment: .top, spacing: 8) {
                            inputColumn(
                                title: "HRV",
                                color: Theme.teal,
                                value: record.hrvRmssd.map { String(format: "%.0f", $0) } ?? "–",
                                unit: "ms",
                                detail: details["hrv"],
                                dimmed: record.hrvRmssd == nil
                            )
                            inputColumn(
                                title: "Resting HR",
                                color: Theme.red,
                                value: record.restingHR.map { String(format: "%.0f", $0) } ?? "–",
                                unit: "bpm",
                                detail: details["rhr"],
                                dimmed: record.restingHR == nil
                            )
                            inputColumn(
                                title: "Respiratory",
                                color: Theme.strainBlue,
                                value: record.respiratoryRate.map { String(format: "%.1f", $0) } ?? "–",
                                unit: "/min",
                                detail: details["resp"],
                                dimmed: record.respiratoryRate == nil
                            )
                        }
                        Text("Compared with your personal 30-day baseline.")
                            .font(Theme.label(8, .bold))
                            .kerning(0.5)
                            .foregroundStyle(Theme.textTertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    EmptyDataHint(text: model.loc("Keine nächtlichen Recovery-Werte für diesen Tag.", "No overnight recovery inputs for this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func hasAnyValue(_ record: DayRecord) -> Bool {
        record.hrvRmssd != nil || record.restingHR != nil || record.respiratoryRate != nil
    }

    private func componentDetails(_ recovery: RecoveryResult?) -> [String: String] {
        guard let recovery else { return [:] }
        var result: [String: String] = [:]
        for component in recovery.components {
            result[component.key] = component.detail
        }
        return result
    }

    private func inputColumn(
        title: String,
        color: Color,
        value: String,
        unit: String,
        detail: String?,
        dimmed: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 5, height: 5)
                Text(title.uppercased())
                    .font(Theme.label(8, .heavy))
                    .kerning(0.8)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(Theme.display(24, .heavy))
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(unit)
                    .font(Theme.label(8, .bold))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }
            Text((detail ?? model.loc("keine Baseline", "no baseline")).uppercased())
                .font(Theme.label(7, .bold))
                .kerning(0.3)
                .foregroundStyle(Theme.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.035))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(color.opacity(0.24), lineWidth: 1)
        )
        .opacity(dimmed ? 0.45 : 1)
    }
}

// MARK: - Schlafphasen-Karte

struct SleepStagesCard: View {
    @Environment(AppModel.self) private var model
    private let stages: [SleepStage] = [.deep, .rem, .light, .awake]

    var body: some View {
        NavigationLink {
            SleepDetailView()
        } label: {
            SectionCard("Sleep stages", accent: Theme.sleepPurple) {
                if let sleep = model.sleep(for: model.selectedDayKey), sleep.hasData, !sleep.stageMinutes.isEmpty {
                    let total = max(stages.reduce(0) { $0 + (sleep.stageMinutes[$1] ?? 0) }, 1)
                    let restorative = sleep.restorativeMinutes
                    let restorativeShare = Int((restorative / max(sleep.sleptMinutes, 1) * 100).rounded())
                    VStack(alignment: .leading, spacing: 12) {
                        stageBar(sleep.stageMinutes, total: total)
                        HStack(alignment: .top, spacing: 8) {
                            ForEach(stages, id: \.self) { stage in
                                stageColumn(stage, minutes: sleep.stageMinutes[stage] ?? 0)
                            }
                        }
                        Divider().overlay(Theme.hairline)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text("Restorative (deep + REM)".uppercased())
                                .font(Theme.label(8, .heavy))
                                .kerning(0.7)
                                .foregroundStyle(Theme.textSecondary)
                            Spacer()
                            Text("\(Fmt.hm(restorative)) h · \(restorativeShare) %")
                                .font(Theme.display(15, .heavy))
                                .monospacedDigit()
                                .foregroundStyle(Theme.sleepPurple)
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Keine Schlafphasen für diesen Tag erfasst.", "No sleep stages recorded for this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func stageBar(_ minutes: [SleepStage: Double], total: Double) -> some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(stages, id: \.self) { stage in
                    let value = minutes[stage] ?? 0
                    if value > 0 {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Theme.stageColor(stage))
                            .frame(width: max(2, geo.size.width * CGFloat(value / total)))
                    }
                }
            }
        }
        .frame(height: 10)
    }

    private func stageColumn(_ stage: SleepStage, minutes: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(minutes > 0 ? Fmt.hm(minutes) : "–")
                .font(Theme.display(18, .heavy))
                .monospacedDigit()
                .foregroundStyle(Theme.stageColor(stage))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            HStack(spacing: 4) {
                Circle().fill(Theme.stageColor(stage)).frame(width: 5, height: 5)
                Text(Theme.stageName(stage).uppercased())
                    .font(Theme.label(8, .heavy))
                    .kerning(0.6)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Sport-Karte (heutige Workouts)

struct WorkoutsCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationLink {
            StrainDetailView()
        } label: {
            SectionCard(model.loc("Sport", "Workouts"), accent: Theme.strainBlue) {
                if let record = model.selectedRecord, !record.workouts.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(Array(record.workouts.enumerated()), id: \.element.id) { index, workout in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Theme.strainBlue.opacity(0.14))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: "figure.run")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundStyle(Theme.strainBlue)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(workout.name)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("\(Fmt.clock(workout.start))\(model.loc(" Uhr", "")) · \(Int(workout.durationMinutes.rounded())) min"
                                         + (workout.averageHR.map { " · Ø \(Int($0.rounded()))" } ?? ""))
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Theme.textSecondary)
                                }
                                Spacer()
                                if let strain = workout.strain {
                                    VStack(spacing: -1) {
                                        Text(String(format: "%.1f", strain))
                                            .font(Theme.display(21, .heavy))
                                            .monospacedDigit()
                                            .foregroundStyle(Theme.strainBlue)
                                        Text("STRAIN")
                                            .font(Theme.label(8, .heavy))
                                            .kerning(0.8)
                                            .foregroundStyle(Theme.textSecondary)
                                    }
                                }
                            }
                            .padding(.vertical, 9)
                            if index < record.workouts.count - 1 {
                                Divider().overlay(Theme.hairline)
                            }
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Kein Workout an diesem Tag erfasst.", "No workout recorded on this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Schritte-Karte

struct StepsCard: View {
    @Environment(AppModel.self) private var model

    private static let goal = 8000.0

    var body: some View {
        SectionCard(model.loc("Schritte", "Steps"), accent: Theme.green) {
            if let steps = model.selectedRecord?.steps {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Text("\(steps)")
                            .font(Theme.display(32, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text(model.loc("VON \(Int(Self.goal)) SCHRITTEN", "OF \(Int(Self.goal)) STEPS"))
                            .font(Theme.label(9, .heavy))
                            .kerning(1.0)
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        if Double(steps) >= Self.goal {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Theme.green)
                        }
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.07))
                            Capsule()
                                .fill(Double(steps) >= Self.goal ? Theme.green : Theme.teal)
                                .frame(width: max(5, geo.size.width * CGFloat(min(1, Double(steps) / Self.goal))))
                        }
                    }
                    .frame(height: 8)
                }
            } else {
                EmptyDataHint(text: model.loc("Keine Schritte für diesen Tag erfasst.", "No steps recorded for this day."))
            }
        }
    }
}
