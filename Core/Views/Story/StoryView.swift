//
//  StoryView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

/// Preview / legacy shell — production navigation uses ``CollectionFlowView`` from the collection list.
struct StoryView: View {
    var body: some View {
        NavigationStack {
            CollectionFlowView(
                collection: Collection(
                    id: UUID(),
                    teamId: nil,
                    userId: UUID(),
                    name: "Preview Collection",
                    season: "FW26",
                    narrative: nil
                )
            )
        }
    }
}

#Preview {
    StoryView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
