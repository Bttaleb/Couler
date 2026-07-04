//
//  AtelierApp.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Updated 4/8/26 — Supabase auth gate, removed SwiftData
//

import SwiftUI
import TipKit

@main
struct AtelierApp: App {
    @State private var authManager = AuthManager(service: SupabaseAuthService())
    
    init() {
        try? Tips.resetDatastore()
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authManager)
        }
    }
}
