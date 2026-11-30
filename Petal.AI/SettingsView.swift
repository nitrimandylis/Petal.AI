import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("remindersOn") private var remindersOn = false

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Reminders") {
                    Toggle("Daily reminder at 9 AM", isOn: $remindersOn)
                }

                Section("Feedback") {
                    Link("Send feedback", destination: URL(string: "mailto:nikolas.trim8@gmail.com?subject=Petal%20feedback")!)
                }

                Section("About") {
                    LabeledContent("Version", value: version)
                    LabeledContent("Developer", value: "Nick Trimandylis")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") {
                    dismiss()
                }
            }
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
