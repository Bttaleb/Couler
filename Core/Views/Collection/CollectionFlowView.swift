//
//  CollectionFlowView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI
import TipKit

//Single parent for the collection pipeline (Story → Design → Fabrics → Fitting → Approval).
//Holds `collection.id` for Supabase-backed screens and shared `currentStep` for ``MainHeaderView``.

struct CollectionFlowView: View {
    @State private var collection: Collection

    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var authManager

    @State private var currentStep: Int = 0
    @State private var fittingViewModel: FittingViewModel

    init(collection: Collection) {
        self.collection = collection
        _fittingViewModel = State(initialValue: FittingViewModel(collectionId: collection.id))
    }

    let stepperTip = StoryViewTip()
    let returnTip = FabricViewTip()
    
    var body: some View {
        ZStack {
            Color.coulerCream
                .ignoresSafeArea()

            VStack(spacing: 0) {
                VStack (spacing: 4) {
                    MainHeaderView(seasonDisplay: headerSeasonLabel, currentStep: $currentStep, showLogoButton: currentStep == 2)
                        .frame(height: 88)
                        .popoverTip(currentStep == 0 ? stepperTip : nil, arrowEdge: .top)
                        .tipBackgroundInteraction(.enabled)

                    ZStack {
                        pipelineStage(stage: 0) {
                            MoodboardView(collection: $collection, currentStep: $currentStep)
                        }
                        
                        pipelineStage(stage: 1) {
                            DesignView(collectionId: collection.id, currentStep: $currentStep)
                        }
                        
                        pipelineStage(stage: 2) {
                            FabricsLinkingView(
                                collectionId: collection.id,
                                collectionSeasonLabel: headerSeasonLabel,
                                currentStep: $currentStep
                            )
                        }
                        
                        pipelineStage(stage: 3) {
                            FittingRoomView(
                                viewModel: fittingViewModel,
                                collectionName: collection.name,
                                onNext: {
                                    Task { @MainActor in
                                        await fittingViewModel.flushPendingPredefinedFitNotes()
                                        withAnimation(.spring()) { currentStep = 4 }
                                    }
                                }
                            )
                        }
                        
                        pipelineStage(stage: 4) {
                            FinalApprovalView(
                                viewModel: fittingViewModel,
                                collectionName: collection.name,
                                onBack: { dismiss() }
                            )
                        }
                    }
                    .padding(.top, 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    /// Fitting + Approval stay mounted while hidden; reload shared VM whenever either stage is shown.
                    .task(id: currentStep) {
                        fittingViewModel.currentUserId = authManager.currentUserId
                        guard currentStep == 3 || currentStep == 4 else { return }
                        await fittingViewModel.load()
                    }
                }
            }
        }
        .onChange(of: currentStep) { _, _ in
            stepperTip.invalidate(reason: .actionPerformed)
        }
        
        .toolbar(.hidden, for: .tabBar)
        // Custom back: COU/LER in ``MainHeaderView`` calls `dismiss()` — hide system bar to save vertical space.
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerSeasonLabel: String {
        let s = collection.season?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return s.isEmpty ? collection.name : s
    }

    @ViewBuilder
    private func pipelineStage(stage: Int, @ViewBuilder content: () -> some View) -> some View {
        content()
            .opacity(currentStep == stage ? 1 : 0)
            .allowsHitTesting(currentStep == stage)
            .accessibilityHidden(currentStep != stage)
    }
}

#Preview("Pipeline") {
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
    .environment(AuthManager(service: SupabaseAuthService()))
}
