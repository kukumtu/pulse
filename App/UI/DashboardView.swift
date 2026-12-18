import SwiftUI

struct DashboardView: View {
    @Environment(AppModel.self) private var model
    @State private var showCustomize = false
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                if model.hasData {
                    content
                } else {
                    emptyState
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showCustomize) {
                DashboardCustomizeSheet()
            }
            .sheet(isPresented: $showShare) {
                ShareCardSheet(dayKey: model.selectedDayKey)
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                topBar
                DayChips()

                if model.syncing {
                    syncBanner
                }
                if let error = model.lastError, !model.syncing {
                    errorBanner(error)
                }
                if let alert = model.healthAlert {
                    alertBanner(alert)
                }

                ForEach(model.visibleModules) { module in
                    moduleView(module)
                }
                footer
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .refreshable {
            if model.isConnected {
                await model.syncNow()
            }
        }
    }

    // MARK: - Header

    private var topBar: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("PULSE")
                        .font(Theme.label(11, .heavy))
                        .kerning(2.6)
                        .foregroundStyle(Theme.green)
                    if model.demoMode {
                        PillBadge(text: "Demo", color: Theme.yellow)
                    }
                }
                Text(Fmt.dayTitle(model.selectedDayKey))
                    .font(Theme.display(29, .heavy))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                if model.hasData {
                    topButton(icon: "square.and.arrow.up", label: model.loc("Als Bild teilen", "Share as image")) {
                        showShare = true
                    }
                }
                topButton(icon: "slider.horizontal.3", label: model.loc("Heute anpassen", "Customize Today")) {
                    showCustomize = true
                }
                if model.isConnected {
                    topButton(
                        icon: "arrow.triangle.2.circlepath",
                        label: model.loc("Jetzt synchronisieren", "Sync now"),
                        spinning: model.syncing
                    ) {
                        Task { await model.syncNow() }
                    }
                    .disabled(model.syncing)
                }
            }
        }
    }

    private func topButton(icon: String, label: String, spinning: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Theme.cardElevated)
                    .frame(width: 38, height: 38)
                    .overlay(Circle().stroke(Theme.hairline, lineWidth: 1))
                if spinning {
                    ProgressView()
                        .controlSize(.mini)
                        .tint(.white)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            topBar
            Spacer()
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Theme.green.opacity(0.12))
                        .frame(width: 86, height: 86)
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(Theme.green)
                }
                Text("PULSE")
                    .font(Theme.display(34, .black))
                    .kerning(2)
                    .foregroundStyle(Theme.textPrimary)
                Text(model.isConnected
                     ? model.loc("Noch keine Daten – starte oben rechts eine Synchronisierung.", "No data yet – tap sync in the top right corner.")
                     : model.loc("Keine Daten vorhanden. Verbinde Google Health oder starte den Demo-Modus unter „Mehr“.", "No data. Connect Google Health or start demo mode under More."))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 28)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Module

    @ViewBuilder
    private func moduleView(_ module: DashboardModule) -> some View {
        switch module {
        case .overview: TodayOverviewCard()
        case .recovery: recoveryCard
        case .recoveryInputs: RecoveryInputsCard()
        case .age: ageCard
        case .sleep: sleepCard
        case .sleepStages: SleepStagesCard()
        case .strain: strainCard
        case .workouts: WorkoutsCard()
        case .steps: StepsCard()
        case .health: healthCard
        case .journal: JournalCard()
        }
    }

    // MARK: - Banner

    private var syncBanner: some View {
        SectionCard(accent: Theme.teal) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(Theme.teal)
                    Text(model.syncMessage.uppercased())
                        .font(Theme.label(10, .bold))
                        .kerning(1.2)
                        .foregroundStyle(Theme.textSecondary)
                }
                ProgressView(value: model.syncFraction)
                    .tint(Theme.teal)
            }
        }
    }

    private func errorBanner(_ message: String) -> some View {
        SectionCard(accent: Theme.yellow) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(Theme.yellow)
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Button {
                    model.lastError = nil
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
    }

    private func alertBanner(_ alert: HealthAlert) -> some View {
        SectionCard(accent: Theme.orange) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "waveform.path.ecg.rectangle.fill")
                    .foregroundStyle(Theme.orange)
                VStack(alignment: .leading, spacing: 3) {
                    Text(model.loc("Gesundheits-Hinweis", "Health notice").uppercased())
                        .font(Theme.label(10, .heavy))
                        .kerning(1.2)
                        .foregroundStyle(Theme.textPrimary)
                    Text(alert.message)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
            }
        }
    }

    // MARK: - Recovery

    private var recoveryCard: some View {
        let recovery = model.recovery(for: model.selectedDayKey)
        let color = recovery.map { Theme.recoveryColor(zone: $0.zone) } ?? Theme.textSecondary
        return NavigationLink {
            RecoveryDetailView()
        } label: {
            SectionCard("Recovery", accent: color) {
                if let recovery {
                    HStack(spacing: 16) {
                        RingGauge(
                            progress: Double(recovery.score) / 100,
                            color: color,
                            lineWidth: 13
                        ) {
                            VStack(spacing: -4) {
                                Text("\(recovery.score)")
                                    .font(Theme.display(44, .black))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text("%")
                                    .font(Theme.label(10, .heavy))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                        .frame(width: 118, height: 118)

                        VStack(alignment: .leading, spacing: 8) {
                            Text(Theme.recoveryTitle(recovery.zone).uppercased())
                                .font(Theme.label(11, .heavy))
                                .kerning(1.4)
                                .foregroundStyle(color)
                            ForEach(recovery.components, id: \.key) { component in
                                HStack(spacing: 8) {
                                    Text(recoveryComponentLabel(component.key, fallback: component.label, model.language).uppercased())
                                        .font(Theme.label(9, .bold))
                                        .kerning(0.5)
                                        .foregroundStyle(Theme.textSecondary)
                                        .lineLimit(1)
                                    Spacer(minLength: 6)
                                    Text(component.detail.uppercased())
                                        .font(Theme.display(14, .bold).monospacedDigit())
                                        .foregroundStyle(Theme.textPrimary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                            }
                            if recovery.calibrating {
                                PillBadge(text: model.loc("Baseline kalibriert noch (< 5 Nächte)", "Baseline still calibrating (< 5 nights)"), color: Theme.yellow)
                            }
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Keine Recovery-Daten für diesen Tag.", "No recovery data for this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Pulse Alter

    private var ageCard: some View {
        NavigationLink {
            AgeDetailView()
        } label: {
            SectionCard(model.loc("Pulse Alter", "Pulse Age"), accent: Theme.teal) {
                if let result = model.ageResult(for: model.selectedDayKey) {
                    if let pulseAge = result.pulseAge, let delta = result.deltaYears {
                        HStack(alignment: .center, spacing: 18) {
                            VStack(alignment: .leading, spacing: 0) {
                                Text("\(Int(pulseAge.rounded()))")
                                    .font(Theme.display(56, .black))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text(model.loc("Jahre", "years").uppercased())
                                    .font(Theme.label(10, .heavy))
                                    .kerning(1.4)
                                    .foregroundStyle(Theme.textSecondary)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                Text(Self.deltaText(delta).uppercased())
                                    .font(Theme.label(11, .heavy))
                                    .kerning(1.0)
                                    .foregroundStyle(Self.deltaColor(delta))
                                Text(model.loc("Chronologisch: \(result.chronoAge) Jahre", "Chronological: \(result.chronoAge) years"))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(Theme.textSecondary)
                                if let vo2 = result.vo2max {
                                    Text(String(format: model.loc("VO₂max %.0f", "VO₂max %.0f"), vo2)
                                         + (result.vo2maxEstimated ? model.loc(" (geschätzt)", " (estimated)") : ""))
                                        .font(Theme.display(15, .bold))
                                        .foregroundStyle(Theme.textPrimary)
                                }
                                if result.calibrating {
                                    PillBadge(text: model.loc("kalibriert · Tag \(result.calibrationHave)/\(result.calibrationNeed)", "calibrating · day \(result.calibrationHave)/\(result.calibrationNeed)"), color: Theme.yellow)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 9) {
                            Text(model.loc("Wird kalibriert …", "Calibrating …").uppercased())
                                .font(Theme.label(12, .heavy))
                                .kerning(1.2)
                                .foregroundStyle(Theme.textPrimary)
                            Text(model.loc("Sammle mind. \(result.calibrationNeed) Tage Daten – aktuell Tag \(result.calibrationHave)/\(result.calibrationNeed).", "Collecting at least \(result.calibrationNeed) days of data – currently day \(result.calibrationHave)/\(result.calibrationNeed)."))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Theme.textSecondary)
                            ProgressView(value: Double(result.calibrationHave), total: Double(result.calibrationNeed))
                                .tint(Theme.teal)
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Noch keine Daten für das Pulse Alter.", "No data for Pulse Age yet."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    static func deltaText(_ delta: Double) -> String {
        let rounded = Int(abs(delta).rounded())
        if Fmt.language == .de {
            if rounded == 0 { return "Genau in deinem Alter" }
            let unit = rounded == 1 ? "Jahr" : "Jahre"
            return delta < 0 ? "\(rounded) \(unit) jünger" : "\(rounded) \(unit) älter"
        }
        if rounded == 0 { return "Exactly your age" }
        let unit = rounded == 1 ? "year" : "years"
        return delta < 0 ? "\(rounded) \(unit) younger" : "\(rounded) \(unit) older"
    }

    static func deltaColor(_ delta: Double) -> Color {
        if delta <= -1 { return Theme.green }
        if delta >= 1 { return Theme.orange }
        return Theme.textSecondary
    }

    // MARK: - Schlaf

    private var sleepCard: some View {
        NavigationLink {
            SleepDetailView()
        } label: {
            SectionCard(model.loc("Schlaf", "Sleep"), accent: Theme.sleepPurple) {
                if let sleep = model.sleep(for: model.selectedDayKey), sleep.hasData {
                    HStack(spacing: 16) {
                        RingGauge(
                            progress: sleep.performance / 100,
                            color: Theme.sleepPurple,
                            lineWidth: 11
                        ) {
                            VStack(spacing: -4) {
                                Text("\(Int(sleep.performance.rounded()))")
                                    .font(Theme.display(34, .heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text("%")
                                    .font(Theme.label(9, .heavy))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                        .frame(width: 96, height: 96)

                        VStack(alignment: .leading, spacing: 7) {
                            HStack(alignment: .firstTextBaseline, spacing: 5) {
                                Text(Fmt.hm(sleep.sleptMinutes))
                                    .font(Theme.display(27, .heavy))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text("/ \(Fmt.hm(sleep.needMinutes)) H")
                                    .font(Theme.label(10, .bold))
                                    .kerning(0.6)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            if let bed = sleep.bedTime, let wake = sleep.wakeTime {
                                Label("\(Fmt.clock(bed)) – \(Fmt.clock(wake))\(model.loc(" Uhr", ""))", systemImage: "moon.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(sleep.debtAfterMinutes > 5 ? Theme.orange : Theme.green)
                                    .frame(width: 6, height: 6)
                                Text(sleep.debtAfterMinutes > 5
                                     ? model.loc("Schlafschuld: \(Fmt.hm(sleep.debtAfterMinutes)) h", "Sleep debt: \(Fmt.hm(sleep.debtAfterMinutes)) h")
                                     : model.loc("Keine Schlafschuld", "No sleep debt"))
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(sleep.debtAfterMinutes > 5 ? Theme.orange : Theme.green)
                            }
                            if model.selectedDayKey == model.todayKey,
                               let bed = model.bedtimeTonight?.recommendedBedtimeMinutes {
                                Label(model.loc("Ziel heute: bis \(Fmt.clockFromMinutes(bed)) ins Bett", "Tonight: in bed by \(Fmt.clockFromMinutes(bed))"), systemImage: "bed.double.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Theme.sleepPurple)
                            }
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Kein Schlaf für diesen Tag erfasst.", "No sleep recorded for this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Strain

    private var strainCard: some View {
        NavigationLink {
            StrainDetailView()
        } label: {
            SectionCard(model.loc("Tagesbelastung", "Daily strain"), accent: Theme.strainBlue) {
                if let strain = model.strain(for: model.selectedDayKey) {
                    let target = model.recovery(for: model.selectedDayKey)
                        .map { StrainEngine.targetStrain(forRecovery: $0.score) }
                    HStack(spacing: 16) {
                        ArcGauge(
                            fraction: strain.strain / 21,
                            color: Theme.strainBlue,
                            lineWidth: 11,
                            marker: target.map { $0 / 21 }
                        ) {
                            VStack(spacing: -2) {
                                Text(String(format: "%.1f", strain.strain))
                                    .font(Theme.display(30, .black))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text(model.loc("VON 21", "OF 21"))
                                    .font(Theme.label(8, .heavy))
                                    .kerning(0.8)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                        .frame(width: 106, height: 106)

                        VStack(alignment: .leading, spacing: 7) {
                            if let target {
                                Text(model.loc("Ziel heute: \(String(format: "%.1f", target))", "Today\u{2019}s target: \(String(format: "%.1f", target))").uppercased())
                                    .font(Theme.label(10, .heavy))
                                    .kerning(0.8)
                                    .foregroundStyle(Theme.strainBlue)
                            }
                            let active = strain.zoneMinutes.dropFirst(2).reduce(0, +)
                            Text(model.loc("\(Int(active.rounded())) min fordernd oder härter", "\(Int(active.rounded())) min demanding or harder"))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                            if let record = model.selectedRecord, !record.workouts.isEmpty {
                                ForEach(record.workouts.prefix(2), id: \.id) { workout in
                                    HStack(spacing: 6) {
                                        Image(systemName: "figure.run")
                                            .font(.system(size: 10, weight: .bold))
                                            .foregroundStyle(Theme.strainBlue)
                                        Text(workout.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(Theme.textPrimary)
                                            .lineLimit(1)
                                        Spacer(minLength: 4)
                                        if let workoutStrain = workout.strain {
                                            Text(String(format: "%.1f", workoutStrain))
                                                .font(Theme.display(14, .bold).monospacedDigit())
                                                .foregroundStyle(Theme.strainBlue)
                                        }
                                    }
                                }
                            } else {
                                Text(model.loc("Kein Workout erfasst", "No workout recorded"))
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            if let peak = strain.peakHR {
                                Text(model.loc("Max. Puls: \(Int(peak.rounded()))", "Max HR: \(Int(peak.rounded()))").uppercased())
                                    .font(Theme.label(9, .bold))
                                    .kerning(0.6)
                                    .foregroundStyle(Theme.textSecondary)
                            }
                        }
                    }
                } else {
                    EmptyDataHint(text: model.loc("Keine Belastungsdaten für diesen Tag.", "No strain data for this day."))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Health-Monitor

    private var healthCard: some View {
        SectionCard(model.loc("Health-Monitor", "Health monitor"), accent: Theme.green) {
            let statuses = model.healthStatuses
            if statuses.allSatisfy({ $0.state == .noData }) {
                EmptyDataHint(text: model.loc("Keine nächtlichen Messwerte für diesen Tag.", "No overnight measurements for this day."))
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(statuses.enumerated()), id: \.element.kind) { index, status in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Theme.bandColor(status.state))
                                .frame(width: 6, height: 6)
                            Text(status.kind.label(model.language).uppercased())
                                .font(Theme.label(10, .bold))
                                .kerning(0.7)
                                .foregroundStyle(Theme.textSecondary)
                            Spacer(minLength: 6)
                            if let value = status.value {
                                Text(status.kind.formatted(value))
                                    .font(Theme.display(16, .bold))
                                    .monospacedDigit()
                                    .foregroundStyle(Theme.textPrimary)
                                Text(status.kind.unit(model.language).uppercased())
                                    .font(Theme.label(8, .bold))
                                    .foregroundStyle(Theme.textTertiary)
                            } else {
                                Text("–")
                                    .font(Theme.display(16, .bold))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            Text(Theme.bandLabel(status.state).uppercased())
                                .font(Theme.label(8, .heavy))
                                .kerning(0.5)
                                .foregroundStyle(Theme.bandColor(status.state))
                                .frame(width: 78, alignment: .trailing)
                        }
                        .padding(.vertical, 9)
                        if index < statuses.count - 1 {
                            Divider().overlay(Theme.hairline)
                        }
                    }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 7) {
            Capsule()
                .fill(Theme.hairline)
                .frame(width: 36, height: 3)
            if let lastSync = model.lastSyncAt {
                Text(model.loc("Letzter Sync: \(Fmt.relative(lastSync))", "Last sync: \(Fmt.relative(lastSync))").uppercased())
                    .font(Theme.label(9, .bold))
                    .kerning(0.9)
                    .foregroundStyle(Theme.textTertiary)
            } else if model.demoMode {
                Text(model.loc("Demo-Modus – generierte Beispieldaten", "Demo mode – generated sample data").uppercased())
                    .font(Theme.label(9, .bold))
                    .kerning(0.9)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Tages-Chips (WHOOP date strip)

struct DayChips: View {
    @Environment(AppModel.self) private var model

    private var keys: [String] {
        let today = model.todayKey
        return DayKey.keys(from: DayKey.addDays(today, -20), to: today)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(keys, id: \.self) { key in
                        chip(key).id(key)
                    }
                }
                .padding(.vertical, 2)
            }
            .onAppear {
                proxy.scrollTo(model.selectedDayKey, anchor: .trailing)
            }
            .onChange(of: model.selectedDayKey) { _, key in
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo(key, anchor: .trailing)
                }
            }
            .onChange(of: model.todayKey) { _, _ in
                withAnimation(.easeOut(duration: 0.2)) {
                    proxy.scrollTo(model.selectedDayKey, anchor: .trailing)
                }
            }
        }
    }

    private func chip(_ key: String) -> some View {
        let isSelected = key == model.selectedDayKey
        let score = model.recovery(for: key)?.score
        return Button {
            model.selectedDayKey = key
        } label: {
            VStack(spacing: 5) {
                Text(Fmt.weekdayLetter(key).uppercased())
                    .font(Theme.label(9, .bold))
                    .kerning(0.8)
                    .foregroundStyle(isSelected ? Theme.textPrimary : Theme.textTertiary)
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.white : Color.clear)
                        .frame(width: 34, height: 34)
                    Text(Fmt.dayNumber(key))
                        .font(Theme.display(16, isSelected ? .heavy : .semibold))
                        .foregroundStyle(isSelected ? Color.black : Theme.textPrimary)
                }
                Circle()
                    .fill(score.map { Theme.recoveryColor(score: $0) } ?? Theme.stroke)
                    .frame(width: 5, height: 5)
                    .opacity(score == nil ? 0.6 : 1)
            }
            .frame(width: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
