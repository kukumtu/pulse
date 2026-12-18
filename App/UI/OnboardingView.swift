import SwiftUI

struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @State private var showConnectSheet = false
    @State private var step = 0

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if step == 0 {
                welcomePage
            } else {
                ProfileSetupView(
                    onConnect: { showConnectSheet = true },
                    onDemo: { model.startDemo() },
                    onBack: { step = 0 }
                )
            }
        }
        .sheet(isPresented: $showConnectSheet) {
            ConnectSheet()
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)

            ringMark
                .padding(.bottom, 22)

            Text("PULSE")
                .font(Theme.display(42, .black))
                .kerning(4)
                .foregroundStyle(Theme.textPrimary)

            // Sprachwahl direkt beim Einrichten (auch später unter Mehr änderbar).
            Picker("Sprache / Language", selection: Binding(
                get: { model.language },
                set: { model.language = $0 }
            )) {
                ForEach(PulseLanguage.allCases) { lang in
                    Text(lang.label).tag(lang)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 220)
            .padding(.top, 12)

            Text(model.loc("Dein persönliches Recovery-System\nfür die Fitbit Air", "Your personal recovery system\nfor the Fitbit Air").uppercased())
                .font(Theme.label(11, .heavy))
                .kerning(1.8)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.top, 12)

            VStack(spacing: 10) {
                featureRow(icon: "arrow.clockwise.heart.fill", color: Theme.green,
                           title: model.loc("Recovery & Pulse Alter", "Recovery & Pulse Age"),
                           text: model.loc("HRV, Ruhepuls, Schlaf und VO₂max gegen deine persönliche Baseline.", "HRV, resting HR, sleep and VO₂max against your personal baseline."))
                featureRow(icon: "flame.fill", color: Theme.strainBlue,
                           title: model.loc("Strain 0–21", "Strain 0–21"),
                           text: model.loc("Kardiovaskuläre Belastung aus deinen Herzfrequenz-Zonen, wie bei Whoop.", "Cardiovascular load from your heart-rate zones, Whoop-style."))
                featureRow(icon: "bed.double.fill", color: Theme.sleepPurple,
                           title: model.loc("Schlafbedarf & -schuld", "Sleep need & debt"),
                           text: model.loc("Wie viel Schlaf du heute wirklich brauchst – inklusive Phasen-Analyse.", "How much sleep you really need tonight – including stage analysis."))
            }
            .padding(.top, 22)
            .padding(.horizontal, 20)

            Spacer(minLength: 16)

            Button {
                step = 1
            } label: {
                Text(model.loc("Los geht's", "Let's go").uppercased())
                    .font(Theme.label(13, .heavy))
                    .kerning(1.8)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Capsule().fill(Color.white))
                    .foregroundStyle(Color.black)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
    }

    private var ringMark: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.07), lineWidth: 12)
            Circle()
                .trim(from: 0, to: 0.84)
                .stroke(Theme.green, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: Theme.green.opacity(0.45), radius: 7)

            Circle()
                .stroke(Color.white.opacity(0.07), lineWidth: 12)
                .padding(23)
            Circle()
                .trim(from: 0, to: 0.66)
                .stroke(Theme.strainBlue, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(23)
                .shadow(color: Theme.strainBlue.opacity(0.45), radius: 7)

            Circle()
                .stroke(Color.white.opacity(0.07), lineWidth: 12)
                .padding(46)
            Circle()
                .trim(from: 0, to: 0.92)
                .stroke(Theme.sleepPurple, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(46)
                .shadow(color: Theme.sleepPurple.opacity(0.45), radius: 7)

            Image(systemName: "waveform.path.ecg")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(width: 168, height: 168)
    }

    private func featureRow(icon: String, color: Color, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.14))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title.uppercased())
                    .font(Theme.label(11, .heavy))
                    .kerning(0.9)
                    .foregroundStyle(Theme.textPrimary)
                Text(text)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
    }
}

/// Schritt 2 des Onboardings: Profil (Alter, Geschlecht, Größe, Gewicht),
/// danach Verbindung oder Demo. Dieselben Felder liegen auch unter „Mehr".
struct ProfileSetupView: View {
    @Environment(AppModel.self) private var model
    var onConnect: () -> Void
    var onDemo: () -> Void
    var onBack: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    onBack()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .bold))
                        Text(model.loc("Zurück", "Back").uppercased())
                            .font(Theme.label(10, .heavy))
                            .kerning(1.0)
                    }
                }
                .foregroundStyle(Theme.textSecondary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(model.loc("Profil", "Profile").uppercased())
                    .font(Theme.label(10, .heavy))
                    .kerning(2.2)
                    .foregroundStyle(Theme.green)
                Text(model.loc("Dein Profil", "Your profile"))
                    .font(Theme.display(30, .heavy))
                    .foregroundStyle(Theme.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 8)

            Form {
                ProfileFields(model: model)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .tint(Theme.green)
            .listRowBackground(Theme.card)
            .listRowSeparatorTint(Theme.hairline)
            .listSectionSpacing(16)

            VStack(spacing: 10) {
                Button {
                    onConnect()
                } label: {
                    Text(model.loc("Mit Google Health verbinden", "Connect Google Health").uppercased())
                        .font(Theme.label(12, .heavy))
                        .kerning(1.5)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color.white))
                        .foregroundStyle(Color.black)
                }
                Button {
                    onDemo()
                } label: {
                    Text(model.loc("Erstmal mit Demo-Daten starten", "Start with demo data first").uppercased())
                        .font(Theme.label(11, .heavy))
                        .kerning(1.2)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(Theme.card))
                        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 20)
        }
    }
}

/// Wiederverwendbare Profil-Felder (Onboarding + Einstellungen).
struct ProfileFields: View {
    @Bindable var model: AppModel

    var body: some View {
        Section {
            Stepper(value: $model.age, in: 14...90) {
                LabeledContent(model.loc("Alter", "Age"), value: "\(model.age)")
            }
            Picker(model.loc("Geschlecht", "Sex"), selection: $model.sex) {
                ForEach(BiologicalSex.allCases, id: \.self) { sex in
                    Text(sex.label(model.language)).tag(sex)
                }
            }
            HStack {
                Text(model.loc("Größe", "Height"))
                Spacer()
                TextField("cm", value: $model.heightCm, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
                Text("cm").foregroundStyle(Theme.textSecondary)
            }
            HStack {
                Text(model.loc("Gewicht", "Weight"))
                Spacer()
                TextField("kg", value: $model.weightKg, format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
                Text("kg").foregroundStyle(Theme.textSecondary)
            }
        } header: {
            Text(model.loc("Körperdaten", "Body data").uppercased())
                .font(Theme.label(10, .heavy))
                .kerning(1.6)
                .foregroundStyle(Theme.textSecondary)
        } footer: {
            Text(model.loc("Alter und Geschlecht bestimmen die Normkurven fürs Pulse Alter und die max. Herzfrequenz. Größe und Gewicht werden fürs Profil gespeichert (VO₂max ist bereits pro kg normalisiert und ändert sich dadurch nicht).", "Age and sex determine the reference curves for Pulse Age and max heart rate. Height and weight are stored for your profile (VO₂max is already normalized per kg)."))
        }
    }
}

/// Verbindungs-Sheet: Client-ID eingeben + OAuth-Flow starten.
struct ConnectSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var working = false

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ZStack {
                Theme.bg.ignoresSafeArea()
                Form {
                    Section {
                        TextField(model.loc("z. B. 1234567890-abc.apps.googleusercontent.com", "e.g. 1234567890-abc.apps.googleusercontent.com"), text: $model.clientID, axis: .vertical)
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    } header: {
                        header("iOS-Client-ID (Google Cloud)", "iOS client ID (Google Cloud)")
                    } footer: {
                        Text(model.loc("Einmalig nötig: In der Google Cloud Console die **Google Health API** aktivieren, einen OAuth-Client vom Typ **iOS** anlegen und die Client-ID hier einfügen. Schritt-für-Schritt-Anleitung in der README des Projekts.", "One-time setup: enable the **Google Health API** in the Google Cloud Console, create an **iOS** OAuth client and paste the client ID here. Step-by-step guide in the project README."))
                    }

                    // Nach Sideloading weicht die Bundle-ID vom Standard ab (das Tool hängt
                    // die Team-ID an), der iOS-Client muss aber genau diese bekommen.
                    Section {
                        Text(Bundle.main.bundleIdentifier ?? "–")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.textPrimary)
                            .textSelection(.enabled)
                    } header: {
                        header("Bundle-ID dieser App", "Bundle ID of this app")
                    } footer: {
                        Text(model.loc("Genau diese Bundle-ID beim Anlegen des iOS-Clients eintragen. Lange drücken zum Kopieren.", "Enter exactly this bundle ID when creating the iOS client. Long-press to copy."))
                    }

                    Section {
                        Button {
                            working = true
                            Task {
                                await model.connect()
                                working = false
                                if model.isConnected {
                                    dismiss()
                                }
                            }
                        } label: {
                            HStack {
                                if working {
                                    ProgressView().padding(.trailing, 6)
                                }
                                Text((working ? model.loc("Verbinde…", "Connecting…") : model.loc("Bei Google anmelden", "Sign in with Google")).uppercased())
                                    .font(Theme.label(12, .heavy))
                                    .kerning(1.3)
                            }
                        }
                        .disabled(working || !model.oauthConfig.isValid)
                    } footer: {
                        if !model.clientID.isEmpty && !model.oauthConfig.isValid {
                            Text(model.loc("Die Client-ID muss auf .apps.googleusercontent.com enden.", "The client ID must end in .apps.googleusercontent.com."))
                                .foregroundStyle(Theme.red)
                        }
                    }

                    if let error = model.lastError {
                        Section {
                            Text(error)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Theme.red)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Theme.bg)
                .tint(Theme.green)
                .listRowBackground(Theme.card)
                .listRowSeparatorTint(Theme.hairline)
            }
            .navigationTitle("Google Health")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(model.loc("Abbrechen", "Cancel")) { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func header(_ de: String, _ en: String) -> some View {
        Text(model.loc(de, en).uppercased())
            .font(Theme.label(10, .heavy))
            .kerning(1.6)
            .foregroundStyle(Theme.textSecondary)
    }
}
