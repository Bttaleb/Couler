//
//  FabricsLinkingVIew.swift
//  Atelier
//  Holds the state for both view models and modal-opening flag -> fabrics library enlarged
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct FabricsLinkingView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var isLibraryOpen = false
    @State private var viewModel = FabricsViewModel()
    let collectionId: UUID
    @State private var vm: FabricLooksViewModel  // Declare the vm's type

    init(collectionId: UUID) {  // Initialize collectionId so we know which collection to load looks for
        self.collectionId = collectionId
        self._vm = State(initialValue: FabricLooksViewModel(collectionId: collectionId))  // init. the vm
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Left Stack")
            }
            VStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.coulerCream)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            VStack(alignment: .leading) {
                Text("Right Stack")
            }
        }
    }
}

#Preview {
    FabricsLinkingView(collectionId: UUID())
        .environment(AuthManager(service: SupabaseAuthService()))
}
