//
//  FittingRoomView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//


import SwiftUI
import PhotosUI

struct FittingRoomView: View {
    @State var viewModel: FittingViewModel
    @State private var localPhotos: [UIImage] = []
    let collectionName: String
    
    
    // Status pills + predefined notes now write through viewModel (real wiring).
    // Custom notes still scaffolded — auto-spawn UX needs lifecycle decision.
    @State private var customNotesByContext: [String: [CustomNoteDraft]] = [:]
    @State private var lastContextKey: String?

    private var contextKey: String {
        let lookId = viewModel.activeLookId?.uuidString ?? "no-look"
        let garmentId = viewModel.activeGarmentId?.uuidString ?? "no-garment"
        return "\(lookId)|\(garmentId)"
    }

    private func swapContext(from oldKey: String?, to newKey: String) {
        // Predefined notes now flow through viewModel.fitNotes — no local save/load needed.
        // Custom notes still scaffolded.
        if let oldKey = oldKey {
            customNotesByContext[oldKey] = customNotes
        }
        customNotes = customNotesByContext[newKey] ?? [CustomNoteDraft()]
    }

    private func predefinedNoteBinding(area: String) -> Binding<String> {
        Binding(
            get: {
                viewModel.fitNotes.first(where: {
                    $0.area == area && $0.garmentId == viewModel.activeGarmentId
                })?.note ?? ""
            },
            set: { newText in
                if var existing = viewModel.fitNotes.first(where: {
                    $0.area == area && $0.garmentId == viewModel.activeGarmentId
                }) {
                    existing.note = newText
                    existing.updatedAt = Date()
                    Task { await viewModel.updateNote(existing) }
                } else {
                    Task { await viewModel.addNote(area: area, note: newText) }
                }
            }
        )
    }


    var onNext: () -> Void = {}


    
    private let predefinedAreas = ["Fit issue:", "Proportion:", "Fabric Behavior:"]
    
    // Photo picker state
    @State private var showPhotoPicker = false
    @State private var pickedItem: [PhotosPickerItem] = []
    
    
    //custom note
    private struct CustomNoteDraft: Identifiable {
        let id = UUID()
        var area: String = ""
        var note: String = ""
        
    
    }

    @State private var customNotes: [CustomNoteDraft] = [CustomNoteDraft()]
    

    var body: some View {
        ZStack {
            AuthFormColors.page.ignoresSafeArea()

            VStack(spacing: 16) {
                // FittingProgressStepper should go here
                Spacer().frame(height: 64)

                pageHeader

                HStack(alignment: .top, spacing: 16) {
                    // Look tabs sit above the photo box only
                    VStack(spacing: 12) {
                        LookTabBar(
                            looks: viewModel.looks,
                            activeLookId: viewModel.activeLookId,
                            onSelect: { look in
                                Task { await viewModel.selectLook(look) }
                            }
                        )

                        PhotoCarouselView(
                            media: viewModel.media,
                            localImages: localPhotos,
                            onAddTapped: { showPhotoPicker = true }
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

             
                    garmentNotesPanel
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxHeight: .infinity)
                .padding(.horizontal, 24)

                bottomBar
            }
        }
        .task {
            await viewModel.load()
        }
        .onAppear {
            lastContextKey = contextKey
        }
        .onChange(of: contextKey) { _, newKey in
            swapContext(from: lastContextKey, to: newKey)
            lastContextKey = newKey
        }
        // Native iOS photo / video picker — opens when showPhotoPicker flips true
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $pickedItem,
            maxSelectionCount: 10,
            matching: .any(of: [.images, .videos])
        )
        .onChange(of: pickedItem) { _, newItems in
            Task {
                for item in newItems {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        localPhotos.append(image)
                    }
                }
                // Reset so onChange fires again on the next pick
                // (even if user re-picks the same photo)
                pickedItem = []
            }
            // TODO when StorageService is ready:
            //   1. Upload the data to Supabase Storage
            //   2. Get back a URL
            //   3. Call viewModel.addMedia(url: url, type: .photo, lookId: viewModel.activeLookId)
            //   4. Remove the localPhotos array entirely — viewModel.media is the source of truth
        }
    }

    private var pageHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Fitting Room")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(AuthFormColors.ink)
                    .fontWidth(.expanded)
                Text("Add images and document how garments fit on the body, proportion is everything")
                    .font(.subheadline)
                    .foregroundStyle(AuthFormColors.muted)
            }
            Spacer()
            Text(collectionName)
                .font(.subheadline)
                .foregroundStyle(AuthFormColors.muted)
        }
        .padding(.horizontal, 24)
    }

    private var garmentNotesPanel: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                // Section header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Garment Notes")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(AuthFormColors.ink)
                        .fontWidth(.expanded)
                    Text("\(viewModel.activeLook?.name ?? "—") · document each garment below")
                        .font(.caption)
                        .foregroundStyle(AuthFormColors.muted)
                }

                // Garment tabs
                GarmentsTabBar(
                    garments: viewModel.garments,
                    activeGarmentId: viewModel.activeGarmentId,
                    onSelect: { garment in
                        Task { await viewModel.selectGarment(garment) }
                    }
                )

                // Linked fabrics fabric link comes from Fabric Selection stage
                VStack(alignment: .leading, spacing: -16) {
                    Text("")
                        .font(.caption2)
                        .tracking(1.2)
                        .foregroundStyle(AuthFormColors.muted)

                    if let fabric = viewModel.activeGarment?.fabric.first {
                            GarmentsFabricCard(
                                fabric: fabric,
                                onchangetapped: {
                                    // fabric picker sheet will go here in future
                                }
                            )
                        } else {
                            Text("No fabric linked yet")
                                .font(.caption)
                                .foregroundStyle(AuthFormColors.muted)
                                .padding(.vertical, 12)
                        }
                    }

                // Three predefined note slots — bound directly to viewModel.fitNotes
                VStack(spacing: 14) {
                    ForEach(predefinedAreas, id: \.self) { area in
                        FitNoteCardView(
                            area: area,
                            note: predefinedNoteBinding(area: area)
                        )
                    }
                }
                
                
                Divider().padding(.vertical, 4)

                // Custom notes
                VStack(spacing: 14) {
                    ForEach($customNotes) { $draft in
                        CustomNoteCardView(
                            area: $draft.area,
                            note: $draft.note
                        )
                    }
                }
                .onChange(of: customNotes.last?.area ?? "") { _, newValue in
                    // Whenever the bottom placeholder gets its first character
                    // append a new empty draft below that becomes the next placeholder
                    if !newValue.isEmpty {
                        customNotes.append(CustomNoteDraft())
                    }
                }

                statusSection
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
        )
    }


    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Overall Status — \(viewModel.activeGarment?.name ?? "")")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)

            HStack(spacing: 10) {
                ForEach(Garment.FittingStatus.allCases, id: \.self) { status in
                    Button {
                        Task { await viewModel.setFittingStatus(status) }
                    } label: {
                        FitStatusBadgeView(status: status)
                            .opacity(
                                viewModel.activeGarment?.fittingStatus == status
                                    ? 1.0
                                    : 0.4
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }


    private var bottomBar: some View {
        HStack {
            Spacer()
            Button(action: onNext) {
                Text("Next")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 160, height: 52)
                    .background(Capsule().fill(AuthFormColors.ink))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
    }
}


#Preview {
    let vm = FittingViewModel(collectionId: UUID())
    vm.isPreview = true

    vm.looks = (1...8).map {
        Look(collectionId: vm.collectionId, name: "Look 0\($0)")
    }
    vm.activeLookId = vm.looks.first?.id

    let lookId = vm.activeLookId ?? UUID()
    vm.garments = ["Blazer", "Shirt", "Trouser"].map {
        Garment(lookId: lookId, name: $0)
    }
    vm.activeGarmentId = vm.garments.first?.id

    return FittingRoomView(
        viewModel: vm,
        collectionName: ""
    )
}

// TODO: addNote(area:note:)        — calls DatabaseService.createFitNote
// TODO: updateNote(_:)              — calls DatabaseService.updateFitNote
// TODO: deleteNote(_:)              — calls DatabaseService.deleteFitNote
// TODO: setFittingStatus(_:)        — calls DatabaseService.updateGarment with new status
// TODO: addMedia(url:type:lookId:) — calls DatabaseService.createMedia
// TODO: deleteMedia(_:)             — calls DatabaseService.deleteMedia
//


//Fill in the 6 TODO methods in FittingViewModel.swift (each calls a DatabaseService method).^^

//Replace the local @State in FittingRoomView.swift with calls to those new ViewModel methods.



//Wire StorageService for photo uploads to Supabase Storage.

//Run the 3 SQL migrations on Supabase. below

//-- Allow video as a media type
//ALTER TYPE media_type ADD VALUE 'video';

//-- Link fit notes to a specific garment
//ALTER TABLE fit_notes ADD COLUMN garment_id UUID REFERENCES garments(id) ON DELETE CASCADE;

//-- Per-garment fitting status (Needs Work / Pending / Approved)
//ALTER TABLE garments ADD COLUMN fitting_status TEXT DEFAULT 'pending';


//Plug FittingRoomView into the parent stage router.
