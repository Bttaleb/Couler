//
//  AtelierApp.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//
import SwiftData
import SwiftUI

@main
struct AtelierApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: [
                    Collection.self,
                    Garment.self,
                    Fabric.self,
                    FitNote.self,
                    Approval.self,
                    User.self
                ])
        }
    }
}
