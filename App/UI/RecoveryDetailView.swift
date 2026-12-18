import SwiftUI

struct RecoveryDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let recovery = model.recovery(for: model.selectedDayKey) {
                    heroCard(recovery)
                    componentsCard(recovery)
                    hrvCard(recovery)
                    rhrCard(recovery)
                } else {
                    SectionCard {
                        EmptyDataHint(text: model.loc("Keine Recovery-Daten für diesen Tag.", "No recovery data for this day."))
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

    private func heroCard(_ recovery: RecoveryResult) -> some View {
        let color = Theme.recoveryColor(zone: recovery.zone)
        return WhoopHeroCard(accent: color) {
            VStack(spacing: 14) {
                HStack {
                    Text(Fmt.dayTitle(model.selectedDayKey).uppercased())
                        .font(Theme.label(10, .heavy))
                        .kerning(1.6)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    if recovery.calibrating {
                        PillBadge(text: model.loc("Kalibriert", "Calibrating"), color: Theme.yellow)
                    }
                }

                RingGauge(
                    progress: Double(recovery.score) / 100,
                    color: color,
                    lineWidth: 20
                ) {
                    VStack(spacing: -8) {
                        Text("\(recovery.score)")
                            .font(Theme.display(88, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text("%")
                            .font(Theme.label(15, .heavy))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .frame(width: 224, height: 224)

                VStack(spacing: 5) {
                    Text("RECOVERY")
                        .font(Theme.label(12, .heavy))
                        .kerning(2.6)
                        .foregroundStyle(Theme.textSecondary)
                    Text(Theme.recoveryTitle(recovery.zone).uppercased())
                        .font(Theme.label(15, .heavy))
                        .kerning(1.6)
                        .foregroundStyle(color)
                }

                Text(zoneText(recovery.zone))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
        }
    }

    private func zoneText(_ zone: RecoveryZone) -> String {
        if model.language == .de {
            switch zone {
            case .green: return "Dein Körper ist erholt – ein guter Tag für intensive Belastung."
            case .yellow: return "Mäßig erholt. Moderates Training ist okay, höre auf deinen Körper."
            case .red: return "Dein Körper braucht Erholung. Heute besser regenerieren."
            }
        }
        switch zone {
        case .green: return "Your body is recovered – a good day for intense effort."
        case .yellow: return "Moderately recovered. Moderate training is fine, listen to your body."
        case .red: return "Your body needs recovery. Better to regenerate today."
        }
    }

    private func componentsCard(_ recovery: RecoveryResult) -> some View {
        let color = Theme.recoveryColor(zone: recovery.zone)
        return SectionCard(model.loc("Einflussfaktoren", "Contributing factors"), accent: color) {
            VStack(spacing: 16) {
                ForEach(recovery.components, id: \.key) { component in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            Text(recoveryComponentLabel(component.key, fallback: component.label, model.language).uppercased())
                                .font(Theme.label(11, .heavy))
                                .kerning(1.0)
                                .foregroundStyle(Theme.textPrimary)
                            Text(model.loc("GEWICHT \(Int((component.weight * 100).rounded())) %", "WEIGHT \(Int((component.weight * 100).rounded())) %"))
                                .font(Theme.label(8, .bold))
                                .kerning(0.6)
                                .foregroundStyle(Theme.textTertiary)
                            Spacer(minLength: 4)
                            Text(component.detail)
                                .font(Theme.display(14, .bold).monospacedDigit())
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.07))
                                Capsule()
                                    .fill(componentColor(component.score01))
                                    .frame(width: max(5, geo.size.width * CGFloat(component.score01)))
                            }
                        }
                        .frame(height: 8)
                    }
                }
            }
        }
    }

    private func componentColor(_ score: Double) -> Color {
        if score >= 0.62 { return Theme.green }
        if score >= 0.38 { return Theme.yellow }
        return Theme.red
    }

    private func hrvCard(_ recovery: RecoveryResult) -> some View {
        SectionCard(model.loc("HRV – letzte 30 Tage", "HRV – last 30 days"), accent: Theme.teal) {
            let points = trendPoints(model.trend(30) { $0.hrvRmssd })
            if points.count >= 2 {
                BaselineLineChart(
                    points: points,
                    baseline: recovery.hrvBaseline,
                    color: Theme.teal,
                    isLogBaseline: true
                )
                Text(model.loc("Band = persönliche Baseline ± 1 SD. Höher als das Band ist gut, darunter deutet auf Belastung hin.", "Band = personal baseline ± 1 SD. Above the band is good, below suggests strain."))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                EmptyDataHint(text: model.loc("Noch zu wenige HRV-Nächte.", "Not enough HRV nights yet."))
            }
        }
    }

    private func rhrCard(_ recovery: RecoveryResult) -> some View {
        SectionCard(model.loc("Ruhepuls – letzte 30 Tage", "Resting HR – last 30 days"), accent: Theme.red) {
            let points = trendPoints(model.trend(30) { $0.restingHR })
            if points.count >= 2 {
                BaselineLineChart(
                    points: points,
                    baseline: recovery.rhrBaseline,
                    color: Theme.red
                )
                Text(model.loc("Ein erhöhter Ruhepuls gegenüber der Baseline ist ein frühes Zeichen für Stress, Krankheit oder unvollständige Erholung.", "A resting heart rate above your baseline is an early sign of stress, illness or incomplete recovery."))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                EmptyDataHint(text: model.loc("Noch zu wenige Ruhepuls-Werte.", "Not enough resting HR values yet."))
            }
        }
    }
}
