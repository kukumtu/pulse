import WidgetKit
import SwiftUI

// Eigenständiges Widget-Target. Liest den Tages-Snapshot aus dem geteilten
// App-Group-Container (die App schreibt ihn via WidgetBridge). Bewusst ohne
// Core-Abhängigkeit — nur Primitive.

/// App Group dieses Builds, gleiche Auswahl wie `WidgetBridge` in der App.
/// Sideloading-Tools können die Gruppe unter `ALTAppGroups` oder unter
/// `group.<Bundle-ID>` anlegen, daher werden alle Kandidaten geprüft und
/// bevorzugt derjenige verwendet, der bereits einen Snapshot enthält.
private let appGroup: String = {
    let fallback = "group.net.dehlwes.pulse"
    let appURL = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
    let hostApp = Bundle(url: appURL)

    var candidates: [String] = []
    for bundle in [Bundle.main, hostApp].compactMap({ $0 }) {
        if let groups = bundle.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] {
            candidates.append(contentsOf: groups)
        } else if let group = bundle.object(forInfoDictionaryKey: "ALTAppGroups") as? String {
            candidates.append(group)
        }
    }
    candidates.append(fallback)
    if let bundleID = hostApp?.bundleIdentifier {
        candidates.append("group." + bundleID)
    }
    if let bundleID = Bundle.main.bundleIdentifier {
        candidates.append("group." + bundleID)
    }

    var seen = Set<String>()
    let unique = candidates.filter { seen.insert($0).inserted }

    if let withData = unique.first(where: { group in
        let defaults = UserDefaults(suiteName: group)
        return defaults?.object(forKey: "recovery.updatedAt") != nil
            || defaults?.object(forKey: "recovery.score") != nil
    }) {
        return withData
    }
    return unique.first {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
    } ?? fallback
}()

/// Sprache aus dem App-Snapshot ("de"/"en", Default en).
private var widgetIsGerman: Bool {
    (UserDefaults(suiteName: appGroup)?.string(forKey: "app.language") ?? "en") == "de"
}

// MARK: - Daten

struct PulseEntry: TimelineEntry {
    let date: Date
    let score: Int?
    let zone: String
    let sleepPerformance: Double?
    let strain: Double?
    let strainTarget: Double?
}

struct PulseProvider: TimelineProvider {
    func placeholder(in context: Context) -> PulseEntry {
        PulseEntry(date: Date(), score: 72, zone: "green", sleepPerformance: 88, strain: 9.5, strainTarget: 14.4)
    }

    func getSnapshot(in context: Context, completion: @escaping (PulseEntry) -> Void) {
        completion(readEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PulseEntry>) -> Void) {
        // Re-read the shared snapshot hourly; syncing itself is handled by the app.
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
        completion(Timeline(entries: [readEntry()], policy: .after(next)))
    }

    private func readEntry() -> PulseEntry {
        let defaults = UserDefaults(suiteName: appGroup)
        func intValue(_ key: String) -> Int? {
            guard defaults?.object(forKey: key) != nil else { return nil }
            return defaults?.integer(forKey: key)
        }
        func doubleValue(_ key: String) -> Double? {
            guard defaults?.object(forKey: key) != nil else { return nil }
            return defaults?.double(forKey: key)
        }
        return PulseEntry(
            date: Date(),
            score: intValue("recovery.score"),
            zone: defaults?.string(forKey: "recovery.zone") ?? "none",
            sleepPerformance: doubleValue("sleep.performance"),
            strain: doubleValue("strain.value"),
            strainTarget: doubleValue("strain.target")
        )
    }
}

// MARK: - Farben & Bausteine

private func zoneColor(_ zone: String) -> Color {
    switch zone {
    case "green": return Color(red: 0.0, green: 0.945, blue: 0.624)
    case "yellow": return Color(red: 1.0, green: 0.839, blue: 0.039)
    case "red": return Color(red: 1.0, green: 0.216, blue: 0.373)
    default: return Color(red: 0.596, green: 0.596, blue: 0.62)
    }
}

private let sleepPurple = Color(red: 0.549, green: 0.482, blue: 1.0)
private let strainBlue = Color(red: 0.0, green: 0.639, blue: 1.0)

private struct WidgetRing: View {
    var value: Double? // 0–1
    var color: Color
    var lineWidth: CGFloat
    var inset: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.16), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(value ?? 0, 0.01), 1)))
                .stroke(
                    color.opacity(value == nil ? 0.25 : 1),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .padding(inset)
    }
}

// MARK: - Kleines Widget: Recovery-Ring

struct RecoveryWidgetView: View {
    var entry: PulseEntry

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [zoneColor(entry.zone).opacity(0.22), .clear],
                center: .center,
                startRadius: 0,
                endRadius: 95
            )

            if let score = entry.score {
                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: CGFloat(max(0.01, min(1, Double(score) / 100))))
                    .stroke(zoneColor(entry.zone), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: -2) {
                    Text("\(score)")
                        .font(.system(size: 38, weight: .black))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text("RECOVERY")
                        .font(.system(size: 8, weight: .heavy))
                        .kerning(1.5)
                        .foregroundStyle(.white.opacity(0.65))
                }
            } else {
                VStack(spacing: 6) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.title2)
                        .foregroundStyle(zoneColor("none"))
                    Text((widgetIsGerman ? "Öffne Pulse" : "Open Pulse").uppercased())
                        .font(.system(size: 8, weight: .heavy))
                        .kerning(1.2)
                        .foregroundStyle(.white.opacity(0.65))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(14)
        .containerBackground(Color.black, for: .widget)
    }
}

struct PulseRecoveryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PulseRecovery", provider: PulseProvider()) { entry in
            RecoveryWidgetView(entry: entry)
        }
        .configurationDisplayName("Recovery")
        .description(widgetIsGerman ? "Dein aktueller Recovery-Score auf einen Blick." : "Your current recovery score at a glance.")
        .supportedFamilies([.systemSmall])
    }
}

// MARK: - Mittleres Widget: Tages-Übersicht (3 Ringe)

struct OverviewWidgetView: View {
    var entry: PulseEntry

    private var strainOfTarget: Double? {
        guard let strain = entry.strain, let target = entry.strainTarget, target > 0 else { return nil }
        return min(1, strain / target)
    }

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [zoneColor(entry.zone).opacity(0.16), .clear],
                center: .leading,
                startRadius: 0,
                endRadius: 190
            )

            HStack(spacing: 16) {
                ZStack {
                    WidgetRing(value: entry.score.map { Double($0) / 100 }, color: zoneColor(entry.zone), lineWidth: 9, inset: 0)
                    WidgetRing(value: entry.sleepPerformance.map { $0 / 100 }, color: sleepPurple, lineWidth: 9, inset: 12)
                    WidgetRing(value: strainOfTarget, color: strainBlue, lineWidth: 9, inset: 24)
                }
                .frame(width: 108, height: 108)

                VStack(alignment: .leading, spacing: 9) {
                    row(color: zoneColor(entry.zone), label: "RECOVERY",
                        value: entry.score.map { "\($0)%" } ?? "–")
                    row(color: sleepPurple, label: widgetIsGerman ? "SCHLAF" : "SLEEP",
                        value: entry.sleepPerformance.map { "\(Int($0.rounded()))%" } ?? "–")
                    row(color: strainBlue, label: "STRAIN",
                        value: strainText)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(Color.black, for: .widget)
    }

    private var strainText: String {
        guard let strain = entry.strain else { return "–" }
        if let target = entry.strainTarget {
            return String(format: "%.1f / %.1f", strain, target)
        }
        return String(format: "%.1f", strain)
    }

    private func row(color: Color, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 8, weight: .heavy))
                .kerning(1.1)
                .foregroundStyle(.white.opacity(0.65))
            Spacer(minLength: 4)
            Text(value)
                .font(.system(size: 16, weight: .heavy).monospacedDigit())
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

struct PulseOverviewWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PulseOverview", provider: PulseProvider()) { entry in
            OverviewWidgetView(entry: entry)
        }
        .configurationDisplayName(widgetIsGerman ? "Tages-Übersicht" : "Daily overview")
        .description(widgetIsGerman ? "Recovery, Schlaf und Strain (relativ zum Tagesziel) auf einen Blick." : "Recovery, sleep and strain (relative to daily target) at a glance.")
        .supportedFamilies([.systemMedium])
    }
}

// MARK: - Bundle

@main
struct PulseWidgets: WidgetBundle {
    var body: some Widget {
        PulseRecoveryWidget()
        PulseOverviewWidget()
    }
}
