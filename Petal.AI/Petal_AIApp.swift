//
//  Petal_AIApp.swift
//  Petal.AI
//
//  Created by Nick on 3/1/25.
//

import SwiftUI

@main
struct Petal_AIApp: App {
    @State private var chat = ChatStore()

    var body: some Scene {
        WindowGroup {
            ChatView()
                .environment(chat)
                .tint(Theme.pink)
        }
    }
}
