import SwiftUI

struct SettingsView: View {
    @AppStorage("remindersOn") private var remindersOn = false

    var body: some View {
        ZStack {
            Theme.primaryPink.ignoresSafeArea()

            VStack(spacing: Theme.cardSpacing) {
                VStack(alignment: .leading) {
                    Text("Reminders")
                        .font(.headline)
                    Toggle("Daily reminder at 9 AM", isOn: $remindersOn)
                        .tint(Theme.accentColor)
                }
                .card()

                VStack(alignment: .leading) {
                    Text("Feedback")
                        .font(.headline)
                    Link("Send feedback", destination: URL(string: "mailto:nikolas.trim8@gmail.com?subject=Petal%20feedback")!)
                        .buttonStyle(PillButtonStyle())
                }
                .card()

                VStack(alignment: .leading) {
                    Text("About")
                        .font(.headline)
                    Text("Version 2.0")
                    Text("Developed by Nick Trimandylis")
                }
                .font(.subheadline)
                .card()

                Spacer()
            }
            .padding(.top)
            .foregroundStyle(.white)
        }
        .onChange(of: remindersOn) {
            if remindersOn {
                Task {
                    // Flip the toggle back if notifications were refused.
                    remindersOn = await Reminders.enable()
                }
            } else {
                Reminders.disable()
            }
        }
    }
}
