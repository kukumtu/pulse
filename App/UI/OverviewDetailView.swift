import SwiftUI

/// WHOOP-style overview: large Recovery dial with Sleep and Strain tiles below.
struct OverviewDetailView: View {
    @Environment(AppModel.self) private var model
    @State private var appear = false

    var body: some View {
        let key = model.selectedDayKey
        let recovery = model.recovery(for: key)
        let sleep = model.sleep(for: key)
        let strain = model.strain(for: key)
        let target = recovery.map { StrainEngine.targetStrain(forRecovery: $0.score) }
        let recoveryColor = recovery.map { Theme.recoveryColor(zone: $0.zone) } ?? Theme.textSecondary
        let sleepHasData = sleep?.hasData == true
        let sleepPerformance = sleepHasData ? (sleep?.performance ?? 0) : nil
        let strainProgress = strain.map { min(1, $0.strain / 21) }
        let strainMarker = target.map { $0 / 21 }
        let targetStrain = target

        ScrollView {
            VStack(spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(model.loc("Übersicht", "Overview").uppercased())
                            .font(Theme.label(11, .heavy))
                            .kerning(2.4)
                            .foregroundStyle(Theme.textSecondary)
                        Text(Fmt.dayTitle(key))
                            .font(Theme.display(30, .heavy))
                            .foregroundStyle(Theme.textPrimary)
                    }
                    Spacer()
                }

                WhoopHeroCard(accent: recoveryColor) {
                    VStack(spacing: 18) {
                        NavigationLink {
                            RecoveryDetailView()
                        } label: {
                            VStack(spacing: 10) {
                                RingGauge(
                                    progress: appear ? (recovery.map { Double($0.score) / 100 } ?? 0.003) : 0.003,
                                    color: recoveryColor,
                                    lineWidth: 18
                                ) {
                                    VStack(spacing: -6) {
                                        Text(recovery.map { "\($0.score)" } ?? "–")
                                            .font(Theme.display(78, .black))
                                            .monospacedDigit()
                                            .foregroundStyle(Theme.textPrimary)
                                        Text("%")
                                            .font(Theme.label(13, .heavy))
                                            .foregroundStyle(Theme.textSecondary)
                                    }
                                }
                                .frame(width: 214, height: 214)

                                Text("RECOVERY")
                                    .font(Theme.label(12, .heavy))
                                    .kerning(2.4)
                                    .foregroundStyle(Theme.textSecondary)
                                Text((recovery.map {
                                    $0.calibrating
                                        ? model.loc("Kalibriert noch", "Calibrating").uppercased()
                                        : zoneName($0.zone).uppercased()
                                } ?? model.loc("Keine Daten", "No data").uppercased()))
                                    .font(Theme.label(13, .heavy))
                                    .kerning(1.3)
                                    .foregroundStyle(recoveryColor)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.plain)

                        HStack(spacing: 10) {
                            NavigationLink {
                                SleepDetailView()
                            } label: {
                                metricTile(
                                    index: 1,
                                    title: model.loc("Schlaf", "Sleep").uppercased(),
                                    color: Theme.sleepPurple,
                                    value: sleepPerformance.map { "\(Int($0.rounded()))%" } ?? "–",
                                    sub: sleepHasData
                                        ? "\(Fmt.hm(sleep?.sleptMinutes ?? 0)) h"
                                        : model.loc("keine Daten", "no data").uppercased()
                                ) {
                                    RingGauge(
                                        progress: appear ? (sleepPerformance.map { $0 / 100 } ?? 0.003) : 0.003,
                                        color: Theme.sleepPurple,
                                        lineWidth: 8
                                    ) { EmptyView() }
                                    .frame(width: 62, height: 62)
                                    .opacity(sleepPerformance == nil ? 0.35 : 1)
                                }
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                StrainDetailView()
                            } label: {
                                metricTile(
                                    index: 2,
                                    title: "STRAIN",
                                    color: Theme.strainBlue,
                                    value: strain.map { String(format: "%.1f", $0.strain) } ?? "–",
                                    sub: targetStrain.map { String(format: model.loc("Ziel %.1f", "Target %.1f"), $0) } ?? model.loc("von 21", "of 21")
                                ) {
                                    ArcGauge(
                                        fraction: appear ? (strainProgress ?? 0) : 0.004,
                                        color: Theme.strainBlue,
                                        lineWidth: 8,
                                        marker: strainMarker
                                    ) { EmptyView() }
                                    .frame(width: 62, height: 62)
                                    .opacity(strainProgress == nil ? 0.35 : 1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Text(model.loc("Antippen für Details – jeder Ring zeigt deinen aktuellen Score im Verhältnis zu deinem persönlichen Ziel.", "Tap for details – each ring shows your current score relative to your personal target."))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 28)
        }
        .whoopScreen()
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            appear = true
        }
        .onDisappear {
            appear = false
        }
    }

    @ViewBuilder
    private func metricTile<G: View>(
        index: Int,
        title: String,
        color: Color,
        value: String,
        sub: String,
        @ViewBuilder gauge: () -> G
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 6, height: 6)
                Text(title)
                    .font(Theme.label(10, .heavy))
                    .kerning(1.4)
                    .foregroundStyle(Theme.textSecondary)
            }
            HStack(alignment: .center, spacing: 10) {
                gauge()
                    .animation(
                        .spring(response: 0.85, dampingFraction: 0.78).delay(Double(index) * 0.12),
                        value: appear
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(Theme.display(28, .heavy))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(sub)
                        .font(Theme.label(9, .bold))
                        .kerning(0.6)
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.045))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.stroke.opacity(0.75), lineWidth: 1)
        )
    }

    private func zoneName(_ zone: RecoveryZone) -> String {
        if model.language == .de {
            switch zone {
            case .green: return "gut erholt"
            case .yellow: return "mäßig erholt"
            case .red: return "wenig erholt"
            }
        }
        switch zone {
        case .green: return "well recovered"
        case .yellow: return "moderately recovered"
        case .red: return "poorly recovered"
        }
    }
}
