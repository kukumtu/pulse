import SwiftUI

// MARK: - Dashboard-Module

/// Die anpassbaren Karten der Heute-Seite. Reihenfolge und Sichtbarkeit
/// werden in den Einstellungen persistiert.
enum DashboardModule: String, CaseIterable, Codable, Identifiable {
    case overview
    case recovery
    case age
    case sleep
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
        case (.age, .de): return "Pulse Alter"
        case (.age, .en): return "Pulse Age"
        case (.sleep, .de): return "Schlaf"
        case (.sleep, .en): return "Sleep"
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
        case .age: return "person.text.rectangle"
        case .sleep: return "bed.double"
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
        case .age: return Theme.teal
        case .sleep: return Theme.sleepPurple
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
