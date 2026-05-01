//
//  CoulerApp.swift
//  Couler
//
//  Created by Bassel Taleb on 4/1/26.
//  Updated 4/8/26 — Supabase auth gate, removed SwiftData
//

import SwiftUI

@main
struct CoulerApp: App {
    @State private var authManager = AuthManager(service: SupabaseAuthService())
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authManager)
        }
    }
}
