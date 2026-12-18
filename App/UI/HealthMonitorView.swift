import SwiftUI

struct HealthMonitorView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        header

                        Text(model.loc("Nächtliche Messwerte im Vergleich zu deinem persönlichen 30-Tage-Baseline-Band (± 1,65 SD). Ausreißer sind frühe Warnzeichen für Krankheit oder Übertraining.", "Overnight measurements compared to your personal 30-day baseline band (± 1.65 SD). Outliers are early warning signs of illness or overtraining."))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        if model.hasData {
                            ForEach(model.healthStatuses, id: \.kind) { status in
                                metricCard(status)
                            }
                        } else {
                            SectionCard {
                                EmptyDataHint(text: model.loc("Keine Daten vorhanden.", "No data available."))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(model.loc("Gesundheit", "Health").uppercased())
                    .font(Theme.label(11, .heavy))
                    .kerning(2.4)
                    .foregroundStyle(Theme.green)
                Text(model.loc("Health-Monitor", "Health Monitor"))
                    .font(Theme.display(30, .heavy))
                    .foregroundStyle(Theme.textPrimary)
            }
            Spacer()
        }
    }

    private func metricCard(_ status: HealthMetricStatus) -> some View {
        let accent = Theme.bandColor(status.state)
        return SectionCard(status.kind.label(model.language), accent: accent) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    if let value = status.value {
                        Text(status.kind.formatted(value))
                            .font(Theme.display(40, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text(status.kind.unit(model.language).uppercased())
                            .font(Theme.label(10, .heavy))
                            .kerning(1.0)
                            .foregroundStyle(Theme.textSecondary)
                    } else {
                        Text("–")
                            .font(Theme.display(40, .black))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    Spacer()
                    PillBadge(
                        text: Theme.bandLabel(status.state),
                        color: accent
                    )
                }

                if let lower = status.lowerBound {
                    let upperText = status.upperBound.map { status.kind.formatted($0) } ?? "∞"
                    Text(model.loc("Normalbereich: \(status.kind.formatted(lower)) – \(upperText) \(status.kind.unit(model.language))", "Normal range: \(status.kind.formatted(lower)) – \(upperText) \(status.kind.unit(model.language))").uppercased())
                        .font(Theme.label(9, .bold))
                        .kerning(0.7)
                        .foregroundStyle(Theme.textSecondary)
                } else if let baseline = status.baseline {
                    Text(model.loc("Baseline: Ø \(status.kind.formatted(baseline.mean)) \(status.kind.unit(model.language)) (\(baseline.count) Nächte)", "Baseline: avg \(status.kind.formatted(baseline.mean)) \(status.kind.unit(model.language)) (\(baseline.count) nights)").uppercased())
                        .font(Theme.label(9, .bold))
                        .kerning(0.7)
                        .foregroundStyle(Theme.textSecondary)
                }

                let points = trendPoints(model.trend(30) { record in
                    metricValue(status.kind, record)
                })
                if points.count >= 2 {
                    Sparkline(points: points, color: accent)
                        .padding(.top, 2)
                }
            }
        }
    }

    private func metricValue(_ kind: HealthMetricKind, _ record: DayRecord) -> Double? {
        switch kind {
        case .restingHR: return record.restingHR
        case .hrv: return record.hrvRmssd
        case .respiratoryRate: return record.respiratoryRate
        case .spo2: return record.spo2Avg
        case .bodyTemp: return record.bodyTemp
        }
    }
}
