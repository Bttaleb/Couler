//
//  FabricsLibView.swift
//  Atelier
//
// Created by Bassel Taleb on 4/1/26
//
// fabric library


import SwiftUI
import UIKit

struct FabricsLibView: View {
    @Environment(AuthManager.self) private var authManager

    var sharedFabricsViewModel: FabricsViewModel? = nil
    var collectionSeasonLabel: String? = nil
    /// IDs already in the session fabric bank (linking flow). Used for checkmarks on cards.
    var bankedFabricIds: Set<UUID> = []
    var onFabricBanked: ((Fabric) -> Void)? = nil

    @State private var ownedViewModel = FabricsViewModel()

    private var isModal: Bool { sharedFabricsViewModel != nil }

    var body: some View {
        Group {
            if let shared = sharedFabricsViewModel {
                FabricsLibraryScreen(
                    viewModel: shared,
                    isModal: true,
                    collectionSeasonLabel: collectionSeasonLabel,
                    bankedFabricIds: bankedFabricIds,
                    onFabricBanked: onFabricBanked
                )
            } else {
                NavigationStack {
                    FabricsLibraryScreen(
                        viewModel: ownedViewModel,
                        isModal: false,
                        collectionSeasonLabel: nil,
                        bankedFabricIds: [],
                        onFabricBanked: nil
                    )
                }
            }
        }
        .task(id: authManager.currentUserId) {
            if let shared = sharedFabricsViewModel {
                // Full-screen library from linking: reload whenever this view appears /
                // auth resolves so defaults + fetched rows aren’t stale.
                shared.userId = authManager.currentUserId
                await shared.loadFabric()
            } else {
                ownedViewModel.userId = authManager.currentUserId
                await ownedViewModel.loadFabric()
            }
        }
    }
}


private struct FabricsLibraryScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: FabricsViewModel

    let isModal: Bool
    let collectionSeasonLabel: String?
    let bankedFabricIds: Set<UUID>
    let onFabricBanked: ((Fabric) -> Void)?

    @State private var searchText = ""
    @State private var categoryMode: FabricCategoryMode = .materialType
    @State private var materialChipSelection = FabricMaterialChip.all.rawValue
    @State private var weightChipSelection = FabricWeightChip.all.rawValue
    @State private var showCreateFabric = false
    @State private var fabricForColorVariants: Fabric?

    private let gridSpacing: CGFloat = 16

    private var gridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: gridSpacing),
            GridItem(.flexible(), spacing: gridSpacing),
            GridItem(.flexible(), spacing: gridSpacing),
        ]
    }

    private var filteredFabrics: [Fabric] {
        var list = viewModel.fabrics

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(q)
                    || $0.material.localizedCaseInsensitiveContains(q)
            }
        }

        if categoryMode == .materialType {
            if let slug = FabricMaterialChip(rawValue: materialChipSelection), slug != .all {
                let needle = slug.filterTerm
                list = list.filter { fabric in
                    let m = fabric.material.trimmingCharacters(in: .whitespacesAndNewlines)
                    return m.localizedCaseInsensitiveCompare(needle) == .orderedSame
                        || m.localizedCaseInsensitiveContains(needle)
                }
            }
        } else {
            if let chip = FabricWeightChip(rawValue: weightChipSelection), chip != .all,
                let w = chip.weight
            {
                list = list.filter { $0.weight == w }
            }
        }

        return list
    }

    private var libraryIsEmpty: Bool {
        viewModel.fabrics.isEmpty && !viewModel.isLoading
    }

    private var filterExcludesEverything: Bool {
        !viewModel.fabrics.isEmpty && filteredFabrics.isEmpty && !viewModel.isLoading
    }

    var body: some View {
        ZStack {
            AuthFormColors.page.ignoresSafeArea()

            VStack(spacing: 0) {
                libraryHeader

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        controlBar
                        categoryRowHiFi
                        gridSection
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .refreshable {
                    await viewModel.loadFabric()
                }
            }
        }
        .sheet(isPresented: $showCreateFabric, onDismiss: {
            Task { await viewModel.loadFabric() }
        }) {
            FabricCreateView(viewModel: viewModel)
                .presentationSizing(.fitted)
                .presentationCornerRadius(22)
                .presentationBackground(AuthFormColors.card)
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $fabricForColorVariants) { fabric in
            FabricSwatchColorPickerSheet(
                fabric: fabric,
                viewModel: viewModel,
                fallbackTint: FabricSwatchFallback.color(forMaterial: fabric.material)
            )
        }
        .overlay {
            if viewModel.isLoading && viewModel.fabrics.isEmpty {
                ProgressView("Loading fabrics…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AuthFormColors.page.opacity(0.92))
            }
        }
        .alert(
            "Fabrics",
            isPresented: Binding(
                get: { viewModel.error != nil },
                set: { if !$0 { viewModel.error = nil } }
            )
        ) {
            Button("OK") { viewModel.error = nil }
        } message: {
            Text(viewModel.error ?? "")
        }
    }

    private var libraryHeader: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Fabrics Library")
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .fontWidth(.expanded)
                    .foregroundStyle(AuthFormColors.ink)
                Text("Import and catalogue your materials")
                    .font(.subheadline)
                    .foregroundStyle(AuthFormColors.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if isModal {
                VStack(alignment: .trailing, spacing: 10) {
                    if let collectionSeasonLabel, !collectionSeasonLabel.isEmpty {
                        Text(collectionSeasonLabel)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(AuthFormColors.muted)
                    }
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(AuthFormColors.muted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var controlBar: some View {
        HStack(alignment: .center, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(AuthFormColors.muted)
                TextField("Search", text: $searchText)
                    .font(.body)
                    .foregroundStyle(AuthFormColors.ink)
                    .tint(AuthFormColors.ink)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
            )
            .frame(maxWidth: .infinity)

            Menu {
                Button("Reset filters") {
                    searchText = ""
                    materialChipSelection = FabricMaterialChip.all.rawValue
                    weightChipSelection = FabricWeightChip.all.rawValue
                }
            } label: {
                Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AuthFormColors.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
                    )
            }

            Button {
                showCreateFabric = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                    Text("Add Custom")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Capsule().fill(AuthFormColors.ink))
            }
            .buttonStyle(.plain)
        }
    }

    private var categoryRowHiFi: some View {
        HStack(alignment: .center, spacing: 14) {
            FabricCategoryModeToggle(mode: $categoryMode)
                .fixedSize(horizontal: true, vertical: false)

            chipScrollRow
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var chipScrollRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if categoryMode == .materialType {
                    ForEach(FabricMaterialChip.allCases.map(\.rawValue), id: \.self) { label in
                        FabricCategoryChip(
                            label: label,
                            isActive: materialChipSelection == label,
                            action: { materialChipSelection = label }
                        )
                    }
                } else {
                    ForEach(FabricWeightChip.allCases.map(\.rawValue), id: \.self) { label in
                        FabricCategoryChip(
                            label: label,
                            isActive: weightChipSelection == label,
                            action: { weightChipSelection = label }
                        )
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    @ViewBuilder
    private var gridSection: some View {
        if libraryIsEmpty {
            ContentUnavailableView(
                "No fabrics yet",
                systemImage: "square.grid.2x2",
                description: Text("Add a custom fabric or pull to refresh.")
            )
            .foregroundStyle(AuthFormColors.muted)
            .padding(.vertical, 200)
        } else if filterExcludesEverything {
            ContentUnavailableView(
                "No matches",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Try another filter or clear search.")
            )
            .foregroundStyle(AuthFormColors.muted)
            .padding(.vertical, 56)
        } else {
            LazyVGrid(columns: gridColumns, spacing: gridSpacing) {
                ForEach(filteredFabrics) { fabric in
                    let fallback = FabricSwatchFallback.color(forMaterial: fabric.material)
                    let isBanked = bankedFabricIds.contains(fabric.id)

                    if let onFabricBanked {
                        FabricLibraryGridCard(
                            fabric: fabric,
                            fallbackSwatchColor: fallback,
                            isBanked: isBanked,
                            onBankTap: {
                                guard !isBanked else { return }
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                onFabricBanked(fabric)
                            },
                            onColorVariantsTap: { fabricForColorVariants = fabric }
                        )
                    } else {
                        NavigationLink {
                            FabricDetailView(fabric: fabric)
                        } label: {
                            FabricLibraryGridCard(
                                fabric: fabric,
                                fallbackSwatchColor: fallback,
                                isBanked: false,
                                onBankTap: nil,
                                onColorVariantsTap: { fabricForColorVariants = fabric }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}


private enum FabricMaterialChip: String, CaseIterable {
    case all = "All"
    case wool = "Wool"
    case silk = "Silk"
    case cotton = "Cotton"
    case linen = "Linen"
    case leather = "Leather"

    var filterTerm: String { rawValue }
}

private enum FabricWeightChip: String, CaseIterable {
    case all = "All"
    case light = "Light"
    case medium = "Medium"
    case heavy = "Heavy"

    var weight: Fabric.FabricWeight? {
        switch self {
        case .all: return nil
        case .light: return .light
        case .medium: return .medium
        case .heavy: return .heavy
        }
    }
}


private struct FabricLibraryGridCard: View {
    let fabric: Fabric
    let fallbackSwatchColor: Color
    var isBanked: Bool = false
    var onBankTap: (() -> Void)?
    let onColorVariantsTap: () -> Void

    private var bankingEnabled: Bool { onBankTap != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                swatchContent
                    .frame(maxWidth: .infinity)
                    .frame(height: 132)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button(action: onColorVariantsTap) {
                    FabricColorVariantPlusBadge()
                }
                .buttonStyle(.plain)
                .padding(.leading, 10)
                .padding(.bottom, 10)
                .accessibilityLabel("Change or add fabric colors for \(fabric.name)")
            }

            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(fabric.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AuthFormColors.ink)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("\(fabric.material) · \(fabric.weight.rawValue.capitalized)")
                        .font(.caption)
                        .foregroundStyle(AuthFormColors.muted)

                    Group {
                        if bankingEnabled && isBanked {
                            HStack(spacing: 5) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.green.opacity(0.92))
                                Text("In fabric bank")
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(AuthFormColors.muted)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(fabric.name) added to fabric bank")
                        } else {
                            Text("Linked: —")
                                .font(.caption2)
                                .foregroundStyle(AuthFormColors.muted)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if let onBankTap {
                    Button(action: onBankTap) {
                        Image(systemName: isBanked ? "checkmark.circle.fill" : "plus")
                            .font(.system(size: isBanked ? 24 : 22, weight: .medium))
                            .foregroundStyle(isBanked ? Color.green.opacity(0.92) : AuthFormColors.ink)
                    }
                    .buttonStyle(.plain)
                    .frame(minWidth: 36, minHeight: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel(
                        isBanked ? "\(fabric.name) already in fabric bank" : "Add \(fabric.name) to fabric bank"
                    )
                    .disabled(isBanked)
                }
            }
            .padding(.top, 2)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
    }

    @ViewBuilder
    private var swatchContent: some View {
        if let hex = fabric.swatchColorHex, let tint = Color(swatchARGBHex: hex) {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(tint)
        } else if let urlStr = fabric.imageUrl, let url = URL(string: urlStr) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .empty:
                    fallbackSwatch
                case .failure:
                    fallbackSwatch
                @unknown default:
                    fallbackSwatch
                }
            }
        } else {
            fallbackSwatch
        }
    }

    private var fallbackSwatch: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(fallbackSwatchColor)
    }
}

private struct FabricColorVariantPlusBadge: View {
    private let diameter: CGFloat = 34

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    AuthFormColors.ink,
                    style: StrokeStyle(lineWidth: 1.2, dash: [4, 3])
                )
                .frame(width: diameter, height: diameter)
            Image(systemName: "plus")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(AuthFormColors.ink)
        }
    }
}

private struct FabricSwatchColorPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let fabric: Fabric
    let viewModel: FabricsViewModel
    let fallbackTint: Color

    @State private var selectedColor: Color
    @State private var saving = false

    init(fabric: Fabric, viewModel: FabricsViewModel, fallbackTint: Color) {
        self.fabric = fabric
        self.viewModel = viewModel
        self.fallbackTint = fallbackTint

        if let hex = fabric.swatchColorHex, let parsed = Color(swatchARGBHex: hex) {
            _selectedColor = State(initialValue: parsed)
        } else {
            _selectedColor = State(initialValue: fallbackTint)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Text(fabric.name)
                    .font(.headline.weight(.semibold))
                    .fontWidth(.expanded)
                    .foregroundStyle(AuthFormColors.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("Chosen color replaces the rectangle on this card (stored on the fabric row). Turn opacity down if you want a tint effect.")
                    .font(.caption)
                    .foregroundStyle(AuthFormColors.muted)
                    .fixedSize(horizontal: false, vertical: true)

                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(selectedColor)
                    .frame(height: 140)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
                    )

                ColorPicker(
                    selection: $selectedColor,
                    supportsOpacity: true
                ) {
                    Label("Open color picker", systemImage: "eyedropper")
                        .font(.body.weight(.medium))
                        .foregroundStyle(AuthFormColors.ink)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))

                Button {
                    Task { await saveCustomSwatch(hex: selectedColor.toARGBHexString()) }
                } label: {
                    Text(saving ? "Saving…" : "Save swatch color")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 22).fill(AuthFormColors.ink))
                }
                .disabled(saving)

                Button {
                    Task { await clearCustomSwatch() }
                } label: {
                    Text("Remove custom color — use photo or default")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(AuthFormColors.muted)
                }
                .disabled(saving)

                Spacer(minLength: 0)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(AuthFormColors.page)
            .navigationTitle("Fabric colors")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func saveCustomSwatch(hex: String?) async {
        guard let hex else { return }
        saving = true
        await viewModel.updateFabricSwatch(id: fabric.id, hex: hex)
        saving = false
        if viewModel.error == nil {
            dismiss()
        }
    }

    private func clearCustomSwatch() async {
        saving = true
        await viewModel.updateFabricSwatch(id: fabric.id, hex: nil)
        saving = false
        if viewModel.error == nil {
            dismiss()
        }
    }
}

enum FabricSwatchFallback {
    static func color(forMaterial material: String) -> Color {
        switch material.lowercased() {
        case "wool": return Color(red: 0.45, green: 0.35, blue: 0.25)
        case "silk": return Color(red: 0.92, green: 0.88, blue: 0.78)
        case "cotton": return Color(red: 0.87, green: 0.82, blue: 0.72)
        case "linen": return Color(red: 0.82, green: 0.76, blue: 0.65)
        case "leather": return Color(red: 0.30, green: 0.20, blue: 0.15)
        default: return Color.gray.opacity(0.35)
        }
    }
}


#Preview() {
    let vm = FabricsViewModel()
    vm.userId = UUID()
    vm.fabrics = [
        Fabric(userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .medium),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy),
        Fabric(userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .medium),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy),
        Fabric(userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .medium),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy),
        Fabric(userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .medium),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy),
        Fabric(userId: UUID(), name: "Silk Charmeuse", material: "Silk", weight: .medium),
        Fabric(userId: UUID(), name: "Harris Tweed", material: "Wool", weight: .heavy),

    ]
    return FabricsLibView(
        sharedFabricsViewModel: vm,
        collectionSeasonLabel: "",
        onFabricBanked: { _ in }
    )
    .environment(AuthManager(service: SupabaseAuthService()))
}
