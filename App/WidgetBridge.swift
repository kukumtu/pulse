import Foundation
import WidgetKit

/// Schreibt einen kleinen Recovery-Snapshot in den geteilten
/// App-Group-Container, den das Widget liest. Bewusst nur Primitive (kein
/// geteilter Typ nötig).
enum WidgetBridge {
    private static let fallbackGroup = "group.net.dehlwes.pulse"

    /// App Group, auf die dieses Build tatsächlich Zugriff hat. Xcode-Builds
    /// nutzen fest `group.net.dehlwes.pulse`. Sideloading-Tools signieren mit
    /// einer eigenen Gruppe neu: SideStore/AltStore tragen sie als
    /// `ALTAppGroups` in die Info.plist ein, andere Tools nutzen
    /// `group.<neue Bundle-ID>`. Gegenstück im Widget: `appGroup` in
    /// PulseWidget.swift, beide synchron halten.
    static let candidateGroups: [String] = {
        var candidates = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? []
        if let single = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? String {
            candidates.append(single)
        }
        candidates.append(fallbackGroup)
        candidates.append("group.net.dehlwes.pulse.widget")
        if let bundleID = Bundle.main.bundleIdentifier {
            candidates.append("group." + bundleID)
            candidates.append("group." + bundleID + ".widget")
        }
        var seen = Set<String>()
        return candidates.filter { seen.insert($0).inserted }
    }()

    static let appGroup: String = {
        candidateGroups.first {
            FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
        } ?? fallbackGroup
    }()

    enum Key {
        static let score = "recovery.score"
        static let zone = "recovery.zone"
        static let sleepPerformance = "sleep.performance"
        static let strain = "strain.value"
        static let strainTarget = "strain.target"
        static let updatedAt = "recovery.updatedAt"
        static let language = "app.language"
    }

    static func publish(
        recovery: RecoveryResult?,
        sleepPerformance: Double?,
        strain: Double?,
        strainTarget: Double?,
        language: PulseLanguage
    ) {
        // Write to every candidate group the app may have been signed with, so
        // the widget finds the snapshot whichever entitlement Sideloadly chose.
        for group in candidateGroups {
            guard let defaults = UserDefaults(suiteName: group) else { continue }
            if let recovery {
                defaults.set(recovery.score, forKey: Key.score)
                defaults.set(recovery.zone.rawValue, forKey: Key.zone)
            } else {
                defaults.removeObject(forKey: Key.score)
                defaults.removeObject(forKey: Key.zone)
            }
            setOrRemove(defaults, sleepPerformance, Key.sleepPerformance)
            setOrRemove(defaults, strain, Key.strain)
            setOrRemove(defaults, strainTarget, Key.strainTarget)
            defaults.set(language.rawValue, forKey: Key.language)
            defaults.set(Date().timeIntervalSince1970, forKey: Key.updatedAt)
            defaults.synchronize()
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func reloadTimelines() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static func setOrRemove(_ defaults: UserDefaults, _ value: Double?, _ key: String) {
        if let value {
            defaults.set(value, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
}
