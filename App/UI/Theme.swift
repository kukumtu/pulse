import SwiftUI

/// WHOOP-inspired design language: pure black canvas, graphite cards,
/// condensed heavy numerals and the signature recovery/strain/sleep accents.
enum Theme {
    // Surfaces
    static let bg = Color(hex: 0x000000)
    static let card = Color(hex: 0x111113)
    static let cardElevated = Color(hex: 0x1C1C1F)
    static let stroke = Color(hex: 0x28282C)
    static let hairline = Color(hex: 0x1E1E21)
    static let textPrimary = Color(hex: 0xFFFFFF)
    static let textSecondary = Color(hex: 0x98989E)
    static let textTertiary = Color(hex: 0x636368)

    // WHOOP metric accents
    static let green = Color(hex: 0x00F19F)     // Recovery — optimal
    static let yellow = Color(hex: 0xFFD60A)    // Recovery — adequate
    static let red = Color(hex: 0xFF375F)       // Recovery — poor
    static let strainBlue = Color(hex: 0x00A3FF) // Strain
    static let sleepPurple = Color(hex: 0x8C7BFF) // Sleep
    static let teal = Color(hex: 0x00E5C3)      // HRV / data accent
    static let orange = Color(hex: 0xFF9F0A)    // Warnings / elevated

    // Heart-rate zone ramp (rest → max)
    static let zoneColors: [Color] = [
        Color(hex: 0x5A5A60),
        Color(hex: 0x2F8FFF),
        Color(hex: 0x00C2A8),
        Color(hex: 0x00F19F),
        Color(hex: 0xFFD60A),
        Color(hex: 0xFF375F)
    ]

    // Typography
    /// Condensed display face for big WHOOP-style numerals.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .heavy) -> Font {
        .system(size: size, weight: weight).width(.condensed)
    }

    /// Compact uppercase label face for eyebrows, section headers and units.
    static func label(_ size: CGFloat = 11, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight)
    }

    static func recoveryColor(zone: RecoveryZone) -> Color {
        switch zone {
        case .green: return green
        case .yellow: return yellow
        case .red: return red
        }
    }

    static func recoveryColor(score: Int) -> Color {
        if score >= 67 { return green }
        if score >= 34 { return yellow }
        return red
    }

    static func recoveryTitle(_ zone: RecoveryZone) -> String {
        let de = Fmt.language == .de
        switch zone {
        case .green: return de ? "Optimal" : "Optimal"
        case .yellow: return de ? "Ausreichend" : "Adequate"
        case .red: return de ? "Erholung nötig" : "Rest needed"
        }
    }

    static func stageColor(_ stage: SleepStage) -> Color {
        switch stage {
        case .awake: return Color(hex: 0xFF4D6D) // Awake — coral red
        case .rem: return Color(hex: 0x4CC9F0)   // REM — cyan
        case .light: return Color(hex: 0x3D7BFF) // Light — blue
        case .deep: return Color(hex: 0x8C7BFF)  // Deep — violet
        case .unknown: return textSecondary
        }
    }

    static func stageName(_ stage: SleepStage) -> String {
        let de = Fmt.language == .de
        switch stage {
        case .awake: return de ? "Wach" : "Awake"
        case .rem: return "REM"
        case .light: return de ? "Leicht" : "Light"
        case .deep: return de ? "Tief" : "Deep"
        case .unknown: return de ? "Unbekannt" : "Unknown"
        }
    }

    static func bandColor(_ state: BandState) -> Color {
        switch state {
        case .inRange: return green
        case .above, .below: return orange
        case .noData, .calibrating: return textSecondary
        }
    }

    static func bandLabel(_ state: BandState) -> String {
        let de = Fmt.language == .de
        switch state {
        case .inRange: return de ? "im Bereich" : "in range"
        case .above: return de ? "erhöht" : "elevated"
        case .below: return de ? "niedrig" : "low"
        case .noData: return de ? "keine Daten" : "no data"
        case .calibrating: return de ? "kalibriert" : "calibrating"
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

/// Formatierungs-Helfer. `language` wird vom AppModel gesetzt und schaltet
/// Locale und feste Texte (Heute/Gestern) um.
enum Fmt {
    /// Aktive Sprache — wird beim Start und bei jedem Wechsel gesetzt.
    static var language: PulseLanguage = .en {
        didSet { rebuildFormatters() }
    }

    private static var locale = Locale(identifier: "en_US")
    private static var clockFormatter = makeFormatter("HH:mm")
    private static var dayTitleFormatter = makeFormatter("EEEE, d. MMMM")
    private static var dayShortFormatter = makeFormatter("EE d.M.")
    private static var weekdayLetterFormatter = makeFormatter("EEEEE")

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = format
        return f
    }

    private static func rebuildFormatters() {
        locale = Locale(identifier: language.localeIdentifier)
        clockFormatter = makeFormatter("HH:mm")
        dayTitleFormatter = makeFormatter(language == .de ? "EEEE, d. MMMM" : "EEEE, MMMM d")
        dayShortFormatter = makeFormatter(language == .de ? "EE d.M." : "EE M/d")
        weekdayLetterFormatter = makeFormatter("EEEEE")
    }

    /// Minuten → "7:36"
    static func hm(_ minutes: Double) -> String {
        let total = Int(minutes.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    static func clock(_ date: Date) -> String {
        clockFormatter.string(from: date)
    }

    /// Minuten seit Mitternacht → "22:55".
    static func clockFromMinutes(_ minutes: Double) -> String {
        let m = (Int(minutes.rounded()) % 1440 + 1440) % 1440
        return String(format: "%02d:%02d", m / 60, m % 60)
    }

    static func dayTitle(_ key: String) -> String {
        guard let date = DayKey.date(from: key) else { return key }
        if key == DayKey.today() { return language == .de ? "Heute" : "Today" }
        if key == DayKey.addDays(DayKey.today(), -1) { return language == .de ? "Gestern" : "Yesterday" }
        return dayTitleFormatter.string(from: date)
    }

    /// Wie `dayTitle`, aber immer mit Datum statt „Heute“/„Gestern“: für
    /// geteilte Bilder, die später angesehen werden.
    static func dayLong(_ key: String) -> String {
        guard let date = DayKey.date(from: key) else { return key }
        return dayTitleFormatter.string(from: date)
    }

    static func dayShort(_ key: String) -> String {
        guard let date = DayKey.date(from: key) else { return key }
        return dayShortFormatter.string(from: date)
    }

    static func weekdayLetter(_ key: String) -> String {
        guard let date = DayKey.date(from: key) else { return "?" }
        return weekdayLetterFormatter.string(from: date)
    }

    static func dayNumber(_ key: String) -> String {
        String(key.suffix(2)).hasPrefix("0") ? String(key.suffix(1)) : String(key.suffix(2))
    }

    static func relative(_ date: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = locale
        f.unitsStyle = .short
        return f.localizedString(for: date, relativeTo: Date())
    }
}
