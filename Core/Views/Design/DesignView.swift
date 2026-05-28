//
//  DesignView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct DesignView: View {
    @State private var selectedLookID: UUID?
    @State private var looksViewModel: LooksViewModel
    @Binding var currentStep: Int

    /// Hi-fi proportions: narrow looks rail · large canvas · details + notes.
    private let leftColumnFraction: CGFloat = 0.155
    private let centerColumnFraction: CGFloat = 0.53
    /// Remainder after gaps is assigned to the right column.

    private let horizontalInset: CGFloat = 18
    private let columnGap: CGFloat = 14

    /// Below this width, fall back to a vertical scroll layout (small window / phone).
    private let threeColumnMinimumWidth: CGFloat = 680

    init(collectionId: UUID, currentStep: Binding<Int>) {
        self._currentStep = currentStep
        _looksViewModel = State(initialValue: LooksViewModel(collectionId: collectionId))
    }

    var body: some View {
        ZStack {
            Color("coulerCream")
                .ignoresSafeArea(edges: [.horizontal, .bottom])

            GeometryReader { geo in
                if geo.size.width >= threeColumnMinimumWidth {
                    iPadStudioLayout(size: geo.size)
                } else {
                    compactScrollLayout
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
        }
    }

    /// Matches landscape hi-fi: three columns fill the stage; Continue sits under the notes card only.
    private func iPadStudioLayout(size: CGSize) -> some View {
        let innerW = size.width - horizontalInset * 2 - columnGap * 2
        let leftW = innerW * leftColumnFraction
        let centerW = innerW * centerColumnFraction
        let rightW = innerW * (1 - leftColumnFraction - centerColumnFraction)

        return HStack(alignment: .top, spacing: columnGap) {
            LooksListView(viewModel: looksViewModel, selectedLookId: $selectedLookID)
                .frame(width: leftW)
                .frame(maxHeight: .infinity)

            DrawingCanvasView(
                expandsToFillContainer: true,
                collectionId: looksViewModel.collectionId,
                activeLookId: $selectedLookID
            )
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .frame(width: centerW)
                .frame(maxHeight: .infinity)

            rightToolsColumn
                .frame(width: rightW)
                .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, horizontalInset)
        .padding(.bottom, 16)
        .frame(width: size.width, height: size.height, alignment: .top)
    }

    private var rightToolsColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            GarmentTagView(lookId: selectedLookID)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 148, idealHeight: 240, maxHeight: 340)

            DesignNotesCardView(viewModel: looksViewModel, lookId: selectedLookID ?? UUID())
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(alignment: .center) {
                Spacer(minLength: 0)
                continueToFabricsButton
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var compactScrollLayout: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 18) {
                LooksListView(viewModel: looksViewModel, selectedLookId: $selectedLookID)

                DrawingCanvasView(
                    expandsToFillContainer: false,
                    collectionId: looksViewModel.collectionId,
                    activeLookId: $selectedLookID
                )
                    .aspectRatio(650 / 750, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                GarmentTagView(lookId: selectedLookID)
                DesignNotesCardView(viewModel: looksViewModel, lookId: selectedLookID ?? UUID())

                HStack {
                    Spacer()
                    continueToFabricsButton
                }
                .padding(.horizontal, horizontalInset)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 24)
        }
    }

    private var continueToFabricsButton: some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.88)) {
                currentStep = 2
            }
        } label: {
            Text("Continue to Fabrics")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 11)
                .background(Color.black)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .fixedSize(horizontal: true, vertical: true)
    }
}

#Preview {
    @Previewable @State var currentStep = 1
    DesignView(collectionId: UUID(), currentStep: $currentStep)
        .environment(AuthManager(service: SupabaseAuthService()))
}
