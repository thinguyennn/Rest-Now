import SwiftUI

struct OnboardingView: View {
    private let options: [Int] = [1, 3, 5, 10, 20, 30, 60]
    private static let minimumRestMinutes = 1
    private static let shortRestDuration: TimeInterval = 20

    private let title: String
    private let subtitle: String
    private let primaryButtonTitle: String
    private let showsProjectLink: Bool

    @State private var selectedWorkMinutes: Int
    @State private var selectedRestMinutes: Int
    @State private var sleepResetMinutes: Int
    @State private var usesShortRest: Bool

    let onCommit: (_ workDuration: TimeInterval, _ restDuration: TimeInterval, _ sleepResetMinutes: Int) -> Void

    init(
        title: String = "Rest Now",
        subtitle: String = "Choose your work and rest durations.",
        primaryButtonTitle: String = "Start",
        initialWorkMinutes: Int = 30,
        initialRestDuration: TimeInterval = 10 * 60,
        initialSleepResetMinutes: Int,
        showsProjectLink: Bool = false,
        onCommit: @escaping (_ workDuration: TimeInterval, _ restDuration: TimeInterval, _ sleepResetMinutes: Int) -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.primaryButtonTitle = primaryButtonTitle
        self.showsProjectLink = showsProjectLink
        self.onCommit = onCommit
        _selectedWorkMinutes = State(initialValue: initialWorkMinutes)
        _selectedRestMinutes = State(initialValue: max(Int(initialRestDuration / 60), Self.minimumRestMinutes))
        _sleepResetMinutes = State(initialValue: initialSleepResetMinutes)
        _usesShortRest = State(initialValue: initialRestDuration == Self.shortRestDuration)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title.weight(.bold))

            Text(subtitle)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 10) {
                Picker("Work Duration", selection: $selectedWorkMinutes) {
                    ForEach(options, id: \.self) { value in
                        Text("\(value)m").tag(value)
                    }
                }
                .pickerStyle(.segmented)
            }

            HStack {
                Text("Rest Duration")

                Spacer()

                Button("20 sec") {
                    usesShortRest = true
                }
                .buttonStyle(.bordered)
                .tint(usesShortRest ? .accentColor : .secondary)

                TextField(
                    "Minutes",
                    value: Binding(
                        get: { selectedRestMinutes },
                        set: { newValue in
                            selectedRestMinutes = newValue
                            usesShortRest = false
                        }
                    ),
                    format: .number
                )
                .multilineTextAlignment(.trailing)
                .frame(width: 56)

                Stepper(
                    "Adjust rest duration",
                    value: Binding(
                        get: { selectedRestMinutes },
                        set: { newValue in
                            selectedRestMinutes = newValue
                            usesShortRest = false
                        }
                    ),
                    in: Self.minimumRestMinutes...Int.max
                )
                .labelsHidden()

                Text("minutes")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Text("Restart work after Mac sleep of")
                Spacer()
                TextField("Sleep duration", value: $sleepResetMinutes, format: .number)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 56)
                Stepper("Adjust sleep duration", value: $sleepResetMinutes, in: 1...Int.max)
                    .labelsHidden()
                Text("minutes")
                    .foregroundStyle(.secondary)
            }
            .help("Start a full work cycle if your Mac sleeps for at least this long. Paused cycles stay paused.")

            if showsProjectLink {
                HStack(spacing: 0) {
                    Text("Rest Now is made by Kausthub Jadhav. Feel free to contribute ")

                    if let url = URL(string: "https://github.com/krjadhav/Rest-Now") {
                        Link("here.", destination: url)
                            .foregroundStyle(.blue)
                    }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            HStack {
                Spacer()

                Button(primaryButtonTitle) {
                    let restMinutes = max(selectedRestMinutes, Self.minimumRestMinutes)
                    let restDuration = usesShortRest ? Self.shortRestDuration : TimeInterval(restMinutes * 60)
                    onCommit(TimeInterval(selectedWorkMinutes * 60), restDuration, sleepResetMinutes)
                }
                .disabled(sleepResetMinutes < 1)
                .keyboardShortcut(.defaultAction)
            }
        }
        .onChange(of: selectedRestMinutes) { _, newValue in
            if newValue < Self.minimumRestMinutes {
                selectedRestMinutes = Self.minimumRestMinutes
            }
        }
        .padding(20)
        .padding(.top, 8)
        .frame(width: 460)
        .background(.regularMaterial.opacity(0.99))
    }
}
