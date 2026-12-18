import SwiftUI

struct AgeDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let result = model.ageResult(for: model.selectedDayKey) {
                    heroCard(result)
                    if result.pulseAge != nil {
                        breakdownCard(result)
                    }
                    vo2Card(result)
                    methodCard
                } else {
                    SectionCard {
                        EmptyDataHint(text: model.loc("Noch keine Daten für das Pulse Alter.", "No data for Pulse Age yet."))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .whoopScreen()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Hero

    private func heroCard(_ result: AgeResult) -> some View {
        let accent: Color = {
            if let delta = result.deltaYears { return DashboardView.deltaColor(delta) }
            return Theme.teal
        }()

        return WhoopHeroCard(accent: accent) {
            if let pulseAge = result.pulseAge, let delta = result.deltaYears {
                VStack(spacing: 12) {
                    HStack {
                        Text(model.loc("Pulse Alter", "Pulse Age").uppercased())
                            .font(Theme.label(11, .heavy))
                            .kerning(2.2)
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        if result.calibrating {
                            PillBadge(
                                text: model.loc("Tag \(result.calibrationHave)/\(result.calibrationNeed)", "Day \(result.calibrationHave)/\(result.calibrationNeed)"),
                                color: Theme.yellow
                            )
                        }
                    }

                    VStack(spacing: -8) {
                        Text("\(Int(pulseAge.rounded()))")
                            .font(Theme.display(104, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text(model.loc("Jahre", "years").uppercased())
                            .font(Theme.label(12, .heavy))
                            .kerning(2.4)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.vertical, 4)

                    PillBadge(text: DashboardView.deltaText(delta), color: accent)

                    Text(model.loc("Dein biologisches Alter aus VO₂max, HRV, Ruhepuls, Schlaf und Aktivität – verglichen mit deinem chronologischen Alter von \(result.chronoAge) Jahren.", "Your biological age from VO₂max, HRV, resting HR, sleep and activity – compared to your chronological age of \(result.chronoAge) years."))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 4)
                }
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Theme.teal.opacity(0.14))
                            .frame(width: 72, height: 72)
                        Image(systemName: "hourglass")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Theme.teal)
                    }
                    Text(model.loc("Wird kalibriert", "Calibrating").uppercased())
                        .font(Theme.label(14, .heavy))
                        .kerning(1.6)
                        .foregroundStyle(Theme.textPrimary)
                    Text(model.loc("Pulse braucht rund \(result.calibrationNeed) Tage mit nächtlichen Messwerten, um dein Alter stabil zu schätzen. Aktuell: Tag \(result.calibrationHave)/\(result.calibrationNeed).", "Pulse needs about \(result.calibrationNeed) days of overnight data to estimate your age reliably. Currently: day \(result.calibrationHave)/\(result.calibrationNeed)."))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                    ProgressView(value: Double(result.calibrationHave), total: Double(result.calibrationNeed))
                        .tint(Theme.teal)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Aufschlüsselung

    private func breakdownCard(_ result: AgeResult) -> some View {
        SectionCard(model.loc("So setzt es sich zusammen", "How it is composed"), accent: Theme.teal) {
            VStack(spacing: 0) {
                ForEach(Array(result.components.enumerated()), id: \.element.id) { index, component in
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(component.label)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Theme.textPrimary)
                                if component.kind == .equivalent {
                                    Text(model.loc("Äquivalenzalter", "Equivalent age").uppercased())
                                        .font(Theme.label(8, .heavy))
                                        .kerning(0.6)
                                        .foregroundStyle(Theme.textSecondary)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 3)
                                        .background(Capsule().fill(Theme.cardElevated))
                                }
                            }
                            Text(component.detail)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                        Text(deltaBadge(component.deltaYears))
                            .font(Theme.display(18, .heavy).monospacedDigit())
                            .foregroundStyle(DashboardView.deltaColor(component.deltaYears))
                    }
                    .padding(.vertical, 11)
                    if index < result.components.count - 1 {
                        Divider().overlay(Theme.hairline)
                    }
                }
                Divider().overlay(Theme.hairline)
                Text(model.loc("VO₂max und HRV liefern je ein eigenes Äquivalenzalter (gewichtet 70 / 30). Ruhepuls, Schlaf und Aktivität sind gedeckelte Korrekturen (zusammen max. ±5 Jahre).", "VO₂max and HRV each yield an equivalent age (weighted 70 / 30). Resting HR, sleep and activity are capped corrections (max. ±5 years combined)."))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    // MARK: - VO₂max

    private func vo2Card(_ result: AgeResult) -> some View {
        SectionCard(model.loc("Cardio-Fitness", "Cardio fitness"), accent: Theme.teal) {
            if let vo2 = result.vo2max {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        StatCell(
                            label: "VO₂max",
                            value: String(format: "%.0f", vo2),
                            sub: "ml/kg/min",
                            color: Theme.teal
                        )
                        if let fitnessAge = result.fitnessAge {
                            StatCell(
                                label: model.loc("Fitness-Alter", "Fitness age"),
                                value: "\(Int(fitnessAge.rounded()))",
                                sub: model.loc("aus VO₂max", "from VO₂max"),
                                color: Theme.textPrimary
                            )
                        }
                        StatCell(
                            label: model.loc("Quelle", "Source"),
                            value: result.vo2maxEstimated ? model.loc("Geschätzt", "Estimated") : model.loc("Gemessen", "Measured"),
                            sub: result.vo2maxEstimated ? model.loc("HF-Ratio", "HR ratio") : "Google Health",
                            color: result.vo2maxEstimated ? Theme.orange : Theme.green
                        )
                    }
                    if result.vo2maxEstimated {
                        Text(model.loc("Kein gemessener VO₂max verfügbar – geschätzt über die Herzfrequenz-Ratio (15,3 × Maxpuls/Ruhepuls). Sobald die Fitbit Air per GPS-Lauf einen Cardio-Fitness-Wert liefert, nutzt Pulse diesen automatisch.", "No measured VO₂max available – estimated via the heart-rate ratio (15.3 × max HR / resting HR). Once the Fitbit Air provides a cardio fitness value from a GPS run, Pulse uses it automatically."))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            } else {
                EmptyDataHint(text: model.loc("Noch kein VO₂max – weder gemessen noch schätzbar (dafür braucht es Ruhepuls-Daten).", "No VO₂max yet – neither measured nor estimable (requires resting HR data)."))
            }
        }
    }

    // MARK: - Methodik

    private var methodCard: some View {
        SectionCard(model.loc("Wie wird das gerechnet?", "How is this calculated?"), accent: Theme.teal) {
            VStack(alignment: .leading, spacing: 12) {
                methodRow("1", model.loc("VO₂max → Fitness-Alter", "VO₂max → fitness age"), model.loc("VO₂max ist der stärkste Einzelprädiktor der Lebenserwartung. Der Messwert wird über die FRIEND-Normwerte (50. Perzentil, geschlechtsspezifisch) in ein Alter übersetzt.", "VO₂max is the strongest single predictor of life expectancy. The value is translated into an age via the FRIEND reference norms (50th percentile, sex-specific)."))
                methodRow("2", model.loc("HRV → HRV-Alter", "HRV → HRV age"), model.loc("Der nächtliche RMSSD wird gegen alterstypische Referenzwerte verglichen.", "Nightly RMSSD is compared against age-typical reference values."))
                methodRow("3", model.loc("Korrekturen", "Corrections"), model.loc("Ruhepuls (Mortalitäts-Gradient), Schlafperformance und Aktivität justieren das Ergebnis gedeckelt nach.", "Resting HR (mortality gradient), sleep performance and activity adjust the result within caps."))
                Divider().overlay(Theme.hairline)
                Text(model.loc("Geschlecht (\(model.sex.label(model.language))) und Alter (\(model.age)) fließen in die Normkurven ein – anpassbar im Tab Mehr.", "Sex (\(model.sex.label(model.language))) and age (\(model.age)) feed the reference curves – adjustable in the More tab."))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
                Text(model.loc("Quellen: FRIEND-Register (Kaminsky 2015) · Mandsager, JAMA Netw Open 2018 · Uth, Eur J Appl Physiol 2004 · Zhang, CMAJ 2016. Orientierung, kein medizinischer Befund.", "Sources: FRIEND registry (Kaminsky 2015) · Mandsager, JAMA Netw Open 2018 · Uth, Eur J Appl Physiol 2004 · Zhang, CMAJ 2016. Orientation, not a medical finding."))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Theme.textTertiary.opacity(0.8))
            }
        }
    }

    private func methodRow(_ number: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(Theme.display(20, .black))
                .foregroundStyle(Theme.teal)
                .frame(width: 18, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(title.uppercased())
                    .font(Theme.label(11, .heavy))
                    .kerning(0.8)
                    .foregroundStyle(Theme.textPrimary)
                Text(text)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private func deltaBadge(_ delta: Double) -> String {
        let rounded = Int(delta.rounded())
        if rounded == 0 { return "±0 J" }
        return rounded < 0 ? "\(rounded) J" : "+\(rounded) J"
    }
}
