//
//  LeanPalApp.swift
//  LeanPal
//
//  Created by Pomodoro Zhong on 2024-09-03.
//

import SwiftUI

@main
struct LeanPalApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView(storeLoadError: persistenceController.loadError)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
