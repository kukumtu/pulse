import SwiftUI

struct SleepDetailView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let sleep = model.sleep(for: model.selectedDayKey), sleep.hasData {
                    heroCard(sleep)
                    statsCard(sleep)
                    if let session = model.selectedRecord?.mainSleep, !session.stages.isEmpty {
                        SectionCard(model.loc("Schlafphasen", "Sleep stages"), accent: Theme.sleepPurple) {
                            StagesTimelineView(session: session)
                        }
                        SectionCard(model.loc("Verteilung", "Distribution"), accent: Theme.sleepPurple) {
                            StageDistributionView(stageMinutes: sleep.stageMinutes)
                        }
                    }
                    napsCard
                    trendCard
                } else {
                    SectionCard {
                        EmptyDataHint(text: model.loc("Kein Schlaf für diesen Tag erfasst.", "No sleep recorded for this day."))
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

    private func sleepRating(_ performance: Double) -> String {
        let de = model.language == .de
        switch performance {
        case 85...: return de ? "Optimal" : "Optimal"
        case 70..<85: return de ? "Ausreichend" : "Sufficient"
        default: return de ? "Verbesserungswürdig" : "Needs work"
        }
    }

    private func heroCard(_ sleep: SleepAnalysis) -> some View {
        WhoopHeroCard(accent: Theme.sleepPurple) {
            VStack(spacing: 16) {
                HStack {
                    Text(Fmt.dayTitle(model.selectedDayKey).uppercased())
                        .font(Theme.label(10, .heavy))
                        .kerning(1.6)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    if sleep.napMinutes > 1 {
                        PillBadge(
                            text: model.loc("\(Int(sleep.napMinutes.rounded())) min Nickerchen", "\(Int(sleep.napMinutes.rounded())) min nap"),
                            color: Theme.teal
                        )
                    }
                }

                RingGauge(
                    progress: sleep.performance / 100,
                    color: Theme.sleepPurple,
                    lineWidth: 18
                ) {
                    VStack(spacing: -6) {
                        Text("\(Int(sleep.performance.rounded()))")
                            .font(Theme.display(76, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text("%")
                            .font(Theme.label(13, .heavy))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .frame(width: 200, height: 200)

                VStack(spacing: 5) {
                    Text("SLEEP PERFORMANCE")
                        .font(Theme.label(11, .heavy))
                        .kerning(2.2)
                        .foregroundStyle(Theme.textSecondary)
                    Text(sleepRating(sleep.performance).uppercased())
                        .font(Theme.label(15, .heavy))
                        .kerning(1.5)
                        .foregroundStyle(Theme.sleepPurple)
                }

                HStack(spacing: 16) {
                    VStack(spacing: 3) {
                        Text(Fmt.hm(sleep.sleptMinutes))
                            .font(Theme.display(30, .heavy))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text(model.loc("GESCHLAFEN · BEDARF \(Fmt.hm(sleep.needMinutes)) H", "SLEPT · NEED \(Fmt.hm(sleep.needMinutes)) H"))
                            .font(Theme.label(8, .bold))
                            .kerning(0.7)
                            .foregroundStyle(Theme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)

                    if let bed = sleep.bedTime, let wake = sleep.wakeTime {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(width: 1, height: 34)
                        VStack(spacing: 3) {
                            Text("\(Fmt.clock(bed))–\(Fmt.clock(wake))")
                                .font(Theme.display(24, .bold))
                                .monospacedDigit()
                                .foregroundStyle(Theme.textPrimary)
                            Text(model.loc("BETTZEIT – AUFWACHEN", "BEDTIME – WAKE").uppercased())
                                .font(Theme.label(8, .bold))
                                .kerning(0.7)
                                .foregroundStyle(Theme.textSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 2)
            }
        }
    }

    private func statsCard(_ sleep: SleepAnalysis) -> some View {
        SectionCard(model.loc("Kennzahlen", "Key figures"), accent: Theme.sleepPurple) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                metricTile(
                    label: model.loc("Schlafschuld", "Sleep debt"),
                    value: "\(Fmt.hm(sleep.debtAfterMinutes)) h",
                    color: sleep.debtAfterMinutes > 60 ? Theme.orange : Theme.textPrimary
                )
                metricTile(
                    label: model.loc("Effizienz", "Efficiency"),
                    value: sleep.efficiency.map { "\(Int($0.rounded())) %" } ?? "–"
                )
                metricTile(
                    label: model.loc("Konsistenz", "Consistency"),
                    value: sleep.consistency.map { "\(Int($0.rounded())) %" } ?? "–"
                )
                metricTile(
                    label: model.loc("Erholsam (Tief + REM)", "Restorative (deep + REM)"),
                    value: "\(Fmt.hm(sleep.restorativeMinutes)) h",
                    color: Theme.sleepPurple
                )
                metricTile(
                    label: model.loc("Tiefschlaf", "Deep sleep"),
                    value: "\(Fmt.hm(sleep.stageMinutes[.deep] ?? 0)) h",
                    color: Theme.stageColor(.deep)
                )
                metricTile(
                    label: "REM",
                    value: "\(Fmt.hm(sleep.stageMinutes[.rem] ?? 0)) h",
                    color: Theme.stageColor(.rem)
                )
            }
        }
    }

    private func metricTile(label: String, value: String, color: Color = Theme.textPrimary) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(Theme.display(23, .heavy))
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label.uppercased())
                .font(Theme.label(9, .bold))
                .kerning(0.7)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
    }

    @ViewBuilder
    private var napsCard: some View {
        if let record = model.selectedRecord, !record.naps.isEmpty {
            SectionCard(model.loc("Nickerchen", "Naps"), accent: Theme.teal) {
                VStack(spacing: 12) {
                    ForEach(record.naps, id: \.id) { nap in
                        HStack {
                            Image(systemName: "powersleep")
                                .foregroundStyle(Theme.teal)
                            Text("\(Fmt.clock(nap.start)) – \(Fmt.clock(nap.end))\(model.loc(" Uhr", ""))")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Text("\(Int(nap.minutesAsleep.rounded())) min")
                                .font(Theme.display(15, .bold).monospacedDigit())
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
            }
        }
    }

    private var trendCard: some View {
        SectionCard(model.loc("Letzte 14 Nächte", "Last 14 nights"), accent: Theme.sleepPurple) {
            let slept = trendPoints(model.trend(14) { record in
                model.sleep(for: record.date)?.hasData == true ? model.sleep(for: record.date)?.sleptMinutes : nil
            })
            let need = trendPoints(model.trend(14) { record in
                model.sleep(for: record.date)?.needMinutes
            })
            if slept.count >= 2 {
                SleepTrendChart(slept: slept, need: need)
                HStack(spacing: 14) {
                    HStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: 2).fill(Theme.sleepPurple).frame(width: 10, height: 10)
                        Text(model.loc("Geschlafen", "Slept").uppercased())
                    }
                    HStack(spacing: 5) {
                        Capsule().fill(.white.opacity(0.7)).frame(width: 12, height: 2)
                        Text(model.loc("Bedarf", "Need").uppercased())
                    }
                }
                .font(Theme.label(9, .bold))
                .kerning(0.7)
                .foregroundStyle(Theme.textSecondary)
            } else {
                EmptyDataHint(text: model.loc("Noch zu wenige Nächte für den Trend.", "Not enough nights for a trend yet."))
            }
        }
    }
}
