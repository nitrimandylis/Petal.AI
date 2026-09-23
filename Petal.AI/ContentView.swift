import SwiftUI

struct ContentView: View {
    @State private var selectedTab = "Home"

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag("Home")

            ChatView()
                .tabItem { Label("Chat", systemImage: "message.fill") }
                .tag("Chat")

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag("Settings")
        }
        .tint(Theme.accentColor)
    }
}

#Preview {
    ContentView()
        .environment(ChatStore())
}
