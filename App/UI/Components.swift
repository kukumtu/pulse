import SwiftUI

// MARK: - Screen chrome

extension View {
    /// Pure-black navigation bar with white back button for pushed WHOOP-style
    /// detail screens.
    func whoopScreen() -> some View {
        self
            .background(Theme.bg.ignoresSafeArea())
            .toolbar(.visible, for: .navigationBar)
            .toolbarBackground(Theme.bg, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

// MARK: - Karten

struct SectionCard<Content: View>: View {
    let title: String?
    let accent: Color?
    let content: Content

    init(_ title: String? = nil, accent: Color? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.accent = accent
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let title {
                HStack(spacing: 8) {
                    if let accent {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(accent)
                            .frame(width: 3, height: 12)
                    }
                    Text(title.uppercased())
                        .font(Theme.label(11, .heavy))
                        .kerning(1.8)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            content
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
    }
}

/// Dark hero surface with a soft metric-colored glow, like the top cards in
/// the WHOOP app.
struct WhoopHeroCard<Content: View>: View {
    var accent: Color
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity)
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Theme.card)
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [accent.opacity(0.26), accent.opacity(0.05), .clear],
                                center: .top,
                                startRadius: 0,
                                endRadius: 300
                            )
                        )
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(accent.opacity(0.22), lineWidth: 1)
            )
    }
}

// MARK: - Gauges

struct RingGauge<Center: View>: View {
    var progress: Double // 0–1
    var color: Color
    var lineWidth: CGFloat = 14
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(max(0.003, min(1, progress))))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.45), radius: 7)
            center
        }
        .padding(lineWidth / 2)
    }
}

/// 270°-Bogen für die Strain-Skala (0–21). `marker` (0–1) zeichnet einen
/// weißen Ziel-Strich auf den Bogen (wie Whoops Strain Target).
struct ArcGauge<Center: View>: View {
    var fraction: Double // 0–1
    var color: Color
    var lineWidth: CGFloat = 14
    var marker: Double? = nil
    @ViewBuilder var center: Center

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: 0.75)
                .stroke(Color.white.opacity(0.08), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
            Circle()
                .trim(from: 0, to: 0.75 * CGFloat(max(0.004, min(1, fraction))))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(135))
                .shadow(color: color.opacity(0.45), radius: 7)
            if let marker {
                GeometryReader { geo in
                    let radius = min(geo.size.width, geo.size.height) / 2
                    Capsule()
                        .fill(Color.white)
                        .frame(width: 3, height: lineWidth + 8)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2 - radius)
                        // 12-Uhr-Position → Startpunkt (135°) + Anteil des 270°-Bogens.
                        .rotationEffect(.degrees(Stats.clamp(marker, 0, 1) * 270 - 135))
                }
            }
            center
        }
        .padding(lineWidth / 2)
    }
}

// MARK: - Kleinteile

struct StatCell: View {
    let label: String
    let value: String
    var sub: String? = nil
    var color: Color = Theme.textPrimary

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(Theme.display(24, .heavy))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(label.uppercased())
                .font(Theme.label(10, .bold))
                .kerning(0.8)
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if let sub {
                Text(sub.uppercased())
                    .font(Theme.label(9, .semibold))
                    .kerning(0.5)
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PillBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text.uppercased())
            .font(Theme.label(10, .heavy))
            .kerning(1.0)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(color.opacity(0.14)))
            .overlay(Capsule().stroke(color.opacity(0.35), lineWidth: 1))
            .foregroundStyle(color)
    }
}

struct EmptyDataHint: View {
    let text: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }
}

// MARK: - Tages-Übersicht

/// Konzentrische Ringe: außen Recovery, Mitte Schlaf-Performance, innen
/// Strain relativ zum Tagesziel.
struct TripleRingView: View {
    var recovery: Double?      // 0–1
    var sleep: Double?         // 0–1
    var strainOfTarget: Double? // 0–1 (Strain / Tagesziel, gekappt)
    var recoveryColor: Color
    var lineWidth: CGFloat = 10

    var body: some View {
        ZStack {
            ring(recovery, color: recoveryColor, inset: 0)
            ring(sleep, color: Theme.sleepPurple, inset: lineWidth + 3)
            ring(strainOfTarget, color: Theme.strainBlue, inset: 2 * (lineWidth + 3))
        }
        .padding(lineWidth / 2)
    }

    @ViewBuilder
    private func ring(_ value: Double?, color: Color, inset: CGFloat) -> some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(Stats.clamp(value ?? 0, 0.004, 1)))
                .stroke(
                    color.opacity(value == nil ? 0.3 : 1),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(value == nil ? 0 : 0.35), radius: 4)
        }
        .padding(inset)
    }
}

/// WHOOP-style Daily Overview: large recovery dial with Strain and Sleep
/// tiles underneath. Tapping opens the full overview.
struct TodayOverviewCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        NavigationLink {
            OverviewDetailView()
        } label: {
            cardContent
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var cardContent: some View {
        let key = model.selectedDayKey
        let recovery = model.recovery(for: key)
        let sleep = model.sleep(for: key)
        let strain = model.strain(for: key)
        let target = recovery.map { StrainEngine.targetStrain(forRecovery: $0.score) }
        let recoveryColor = recovery.map { Theme.recoveryColor(zone: $0.zone) } ?? Theme.textSecondary
        let sleepHasData = sleep?.hasData == true
        let strainProgress = strain.map { min(1, $0.strain / 21) }
        let strainMarker = target.map { $0 / 21 }
        let strainUnit = target.map {
            String(format: model.loc("von 21 · Ziel %.1f", "of 21 · target %.1f"), $0)
        } ?? model.loc("von 21", "of 21")

        WhoopHeroCard(accent: recoveryColor) {
            VStack(spacing: 18) {
                HStack {
                    Text(model.loc("Tagesübersicht", "Daily overview").uppercased())
                        .font(Theme.label(11, .heavy))
                        .kerning(1.8)
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.textTertiary)
                }

                RingGauge(
                    progress: recovery.map { Double($0.score) / 100 } ?? 0,
                    color: recoveryColor,
                    lineWidth: 16
                ) {
                    VStack(spacing: -6) {
                        Text(recovery.map { "\($0.score)" } ?? "–")
                            .font(Theme.display(66, .black))
                            .monospacedDigit()
                            .foregroundStyle(Theme.textPrimary)
                        Text("%")
                            .font(Theme.label(13, .heavy))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .frame(width: 176, height: 176)

                VStack(spacing: 4) {
                    Text("RECOVERY")
                        .font(Theme.label(12, .heavy))
                        .kerning(2.4)
                        .foregroundStyle(Theme.textSecondary)
                    if let recovery {
                        Text(Theme.recoveryTitle(recovery.zone).uppercased())
                            .font(Theme.label(13, .heavy))
                            .kerning(1.4)
                            .foregroundStyle(recoveryColor)
                        if recovery.calibrating {
                            Text(model.loc("Baseline kalibriert noch (< 5 Nächte)", "Baseline still calibrating (< 5 nights)"))
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Theme.yellow)
                        }
                    } else {
                        Text(model.loc("Keine Daten", "No data").uppercased())
                            .font(Theme.label(12, .heavy))
                            .kerning(1.4)
                            .foregroundStyle(Theme.textTertiary)
                    }
                }

                HStack(spacing: 10) {
                    miniTile(
                        title: "STRAIN",
                        color: Theme.strainBlue,
                        value: strain.map { String(format: "%.1f", $0.strain) } ?? "–",
                        unit: strainUnit,
                        progress: strainProgress,
                        marker: strainMarker,
                        ringStyle: .arc
                    )
                    miniTile(
                        title: model.loc("SCHLAF", "SLEEP").uppercased(),
                        color: Theme.sleepPurple,
                        value: sleepHasData ? "\(Int((sleep?.performance ?? 0).rounded()))%" : "–",
                        unit: sleepHasData ? "\(Fmt.hm(sleep?.sleptMinutes ?? 0)) h" : model.loc("keine Daten", "no data"),
                        progress: sleepHasData ? (sleep?.performance ?? 0) / 100 : nil,
                        marker: nil,
                        ringStyle: .ring
                    )
                }
            }
        }
    }

    private enum MiniGaugeStyle {
        case ring
        case arc
    }

    private func miniTile(
        title: String,
        color: Color,
        value: String,
        unit: String,
        progress: Double?,
        marker: Double?,
        ringStyle: MiniGaugeStyle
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
                Group {
                    switch ringStyle {
                    case .ring:
                        RingGauge(progress: progress ?? 0, color: color, lineWidth: 7) { EmptyView() }
                    case .arc:
                        ArcGauge(fraction: progress ?? 0, color: color, lineWidth: 7, marker: marker) { EmptyView() }
                    }
                }
                .frame(width: 54, height: 54)
                .opacity(progress == nil ? 0.4 : 1)

                VStack(alignment: .leading, spacing: 1) {
                    Text(value)
                        .font(Theme.display(25, .heavy))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                    Text(unit)
                        .font(Theme.label(9, .bold))
                        .kerning(0.5)
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(12)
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
}

/// Kleines Helferlein: zip für zwei Optionals.
/// Recovery-Komponenten kommen mit deutschem Label aus der Engine — der
/// stabile key erlaubt die Übersetzung im UI.
func recoveryComponentLabel(_ key: String, fallback: String, _ lang: PulseLanguage) -> String {
    guard lang == .en else { return fallback }
    switch key {
    case "hrv": return "HRV"
    case "rhr": return "Resting HR"
    case "sleep": return "Sleep"
    case "resp": return "Respiration"
    default: return fallback
    }
}

func zip2<A, B>(_ a: A?, _ b: B?) -> (A, B)? {
    guard let a, let b else { return nil }
    return (a, b)
}

// MARK: - Journal

/// Faktor-Chips für einen Tag — genutzt von der Dashboard-Karte und dem
/// Morgen-Popup.
struct JournalFactorGrid: View {
    @Environment(AppModel.self) private var model
    let dayKey: String

    var body: some View {
        let entry = model.journalEntry(for: dayKey)
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 108), spacing: 8)],
            alignment: .leading,
            spacing: 8
        ) {
            ForEach(JournalFactor.allCases) { factor in
                let active = entry.factors.contains(factor)
                Button {
                    model.toggleJournal(factor, on: dayKey)
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: factor.symbol)
                            .font(.system(size: 12, weight: .bold))
                        Text(factor.label(model.language))
                            .font(.system(size: 12, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(active ? Theme.green.opacity(0.14) : Theme.cardElevated)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(active ? Theme.green.opacity(0.7) : .clear, lineWidth: 1)
                    )
                    .foregroundStyle(active ? Theme.green : Theme.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct JournalCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        SectionCard("Journal", accent: Theme.green) {
            VStack(alignment: .leading, spacing: 12) {
                Text(model.loc("Was war los? Wirkt sich auf die Recovery der nächsten Nacht aus.", "What happened? Affects the next night\u{2019}s recovery."))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
                JournalFactorGrid(dayKey: model.selectedDayKey)
            }
        }
    }
}

/// Morgen-Popup: kurzer Check-in für gestern, sobald neue Daten da sind.
struct JournalPromptSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let dayKey: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(Fmt.dayTitle(dayKey).uppercased())
                        .font(Theme.label(12, .heavy))
                        .kerning(2)
                        .foregroundStyle(Theme.green)
                    Text(model.loc("Kurzer Check-in: Was war los? Je vollständiger dein Journal, desto besser werden deine Korrelationen.", "Quick check-in: what happened? The more complete your journal, the better your correlations."))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                    JournalFactorGrid(dayKey: dayKey)
                    Button {
                        dismiss()
                    } label: {
                        Text(model.loc("Fertig", "Done").uppercased())
                            .font(Theme.label(13, .heavy))
                            .kerning(1.6)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(Capsule().fill(Color.white))
                            .foregroundStyle(Color.black)
                    }
                    .padding(.top, 6)
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Journal")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }
}

// MARK: - Intensitätszonen

struct ZoneBarsView: View {
    let zoneMinutes: [Double]

    var body: some View {
        let maxMinutes = max(zoneMinutes.max() ?? 1, 1)
        VStack(spacing: 9) {
            ForEach(Array(zoneMinutes.enumerated().reversed()), id: \.offset) { index, minutes in
                HStack(spacing: 10) {
                    Text(StrainEngine.zoneLabels(Fmt.language)[index].uppercased())
                        .font(Theme.label(9, .bold))
                        .kerning(0.6)
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 78, alignment: .leading)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.07))
                            Capsule()
                                .fill(zoneColor(index))
                                .frame(width: max(3, geo.size.width * CGFloat(minutes / maxMinutes)))
                        }
                    }
                    .frame(height: 9)
                    Text(minutes >= 1 ? "\(Int(minutes.rounded()))m" : "–")
                        .font(Theme.display(13, .bold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
    }

    private func zoneColor(_ index: Int) -> Color {
        Theme.zoneColors[min(max(index, 0), Theme.zoneColors.count - 1)]
    }
}

// MARK: - Schlafphasen-Timeline (Hypnogramm)

/// Hypnogramm im „fließenden" Stil: pro Phase eine Zeile mit Label + Dauer,
/// abgerundete Blöcke, verbunden durch dünne Übergangssäulen.
struct StagesTimelineView: View {
    let session: SleepSession

    private let lanes: [SleepStage] = [.awake, .rem, .light, .deep]
    private let rowHeight: CGFloat = 38
    private let blockHeight: CGFloat = 18

    private func laneIndex(_ stage: SleepStage) -> Int {
        lanes.firstIndex(of: stage == .unknown ? .light : stage) ?? 2
    }

    private var sortedStages: [StageSpan] {
        session.stages.sorted { $0.start < $1.start }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                // Label-Spalte: Phase + Dauer, je Zeile so hoch wie eine Lane.
                VStack(spacing: 0) {
                    ForEach(lanes, id: \.self) { stage in
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 5) {
                                Circle().fill(Theme.stageColor(stage)).frame(width: 7, height: 7)
                                Text(Theme.stageName(stage).uppercased())
                                    .font(Theme.label(9, .heavy))
                                    .kerning(0.5)
                                    .foregroundStyle(Theme.textPrimary)
                            }
                            Text(durationText(session.minutes(in: stage)))
                                .font(.system(size: 9).monospacedDigit())
                                .foregroundStyle(Theme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(height: rowHeight)
                    }
                }
                .frame(width: 74)

                hypnogram
                    .frame(height: CGFloat(lanes.count) * rowHeight)
            }

            HStack {
                Text(Fmt.clock(session.start))
                Spacer()
                Text(Fmt.clock(midTime))
                Spacer()
                Text(Fmt.clock(session.end))
            }
            .font(Theme.display(11, .semibold).monospacedDigit())
            .foregroundStyle(Theme.textTertiary)
        }
    }

    private var hypnogram: some View {
        Canvas { context, size in
            let total = session.end.timeIntervalSince(session.start)
            guard total > 0, size.width > 0 else { return }

            func xPos(_ date: Date) -> CGFloat {
                CGFloat(date.timeIntervalSince(session.start) / total) * size.width
            }
            func laneCenter(_ i: Int) -> CGFloat {
                CGFloat(i) * rowHeight + rowHeight / 2
            }

            let spans = sortedStages
            let cornerRadius: CGFloat = 5

            // 1. Pill-Tracks je Lane (dezenter Hintergrund).
            for i in lanes.indices {
                let track = CGRect(x: 0, y: laneCenter(i) - blockHeight / 2, width: size.width, height: blockHeight)
                context.fill(Path(roundedRect: track, cornerRadius: blockHeight / 2), with: .color(Color.white.opacity(0.06)))
            }

            // 2. Übergangssäulen: EINE einheitliche, dezente Farbe.
            for i in 0..<max(0, spans.count - 1) {
                let from = laneIndex(spans[i].stage)
                let to = laneIndex(spans[i + 1].stage)
                guard from != to else { continue }
                let x = xPos(spans[i + 1].start)
                let top = min(laneCenter(from), laneCenter(to)) + blockHeight / 2 - 3
                let bottom = max(laneCenter(from), laneCenter(to)) - blockHeight / 2 + 3
                guard bottom > top else { continue }
                let riser = CGRect(x: x - 1.25, y: top, width: 2.5, height: bottom - top)
                context.fill(Path(roundedRect: riser, cornerRadius: 1.25), with: .color(Theme.textSecondary.opacity(0.35)))
            }

            // 3. Blöcke je Phase.
            for span in spans {
                let i = laneIndex(span.stage)
                let x0 = xPos(span.start)
                let x1 = xPos(span.end)
                let block = CGRect(x: x0, y: laneCenter(i) - blockHeight / 2,
                                   width: max(6, x1 - x0), height: blockHeight)
                context.fill(Path(roundedRect: block, cornerRadius: cornerRadius),
                             with: .color(Theme.stageColor(span.stage)))
            }
        }
    }

    private var midTime: Date {
        Date(timeIntervalSince1970: (session.start.timeIntervalSince1970 + session.end.timeIntervalSince1970) / 2)
    }

    private func durationText(_ minutes: Double) -> String {
        let m = Int(minutes.rounded())
        if m < 60 { return Fmt.language == .de ? "\(m) Min." : "\(m) min" }
        return "\(m / 60) h \(m % 60) min"
    }
}

// MARK: - Phasen-Verteilung

struct StageDistributionView: View {
    let stageMinutes: [SleepStage: Double]

    private var orderedStages: [(SleepStage, Double)] {
        [SleepStage.deep, .rem, .light, .awake].compactMap { stage in
            guard let minutes = stageMinutes[stage], minutes > 0 else { return nil }
            return (stage, minutes)
        }
    }

    var body: some View {
        let total = max(orderedStages.reduce(0) { $0 + $1.1 }, 1)
        VStack(spacing: 12) {
            GeometryReader { geo in
                HStack(spacing: 2) {
                    ForEach(orderedStages, id: \.0) { stage, minutes in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Theme.stageColor(stage))
                            .frame(width: max(2, geo.size.width * CGFloat(minutes / total)))
                    }
                }
            }
            .frame(height: 10)

            VStack(spacing: 7) {
                ForEach(orderedStages, id: \.0) { stage, minutes in
                    HStack {
                        Circle().fill(Theme.stageColor(stage)).frame(width: 7, height: 7)
                        Text(Theme.stageName(stage).uppercased())
                            .font(Theme.label(10, .bold))
                            .kerning(0.8)
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text("\(Fmt.hm(minutes)) h")
                            .font(Theme.display(14, .bold).monospacedDigit())
                            .foregroundStyle(Theme.textPrimary)
                        Text("\(Int((minutes / total * 100).rounded())) %")
                            .font(Theme.display(13, .bold).monospacedDigit())
                            .foregroundStyle(Theme.textSecondary)
                            .frame(width: 44, alignment: .trailing)
                    }
                }
            }
        }
    }
}
