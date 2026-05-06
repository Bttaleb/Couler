//
//  FabricDetailView.swift
//  Atelier
//
//  Read-only view of an existing fabric.
//

import Foundation
import SwiftUI

struct FabricDetailView: View {
    let fabric: Fabric

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                swatch
                header
                metadataRow
                if let notes = fabric.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes").foregroundStyle(.coulerGray).font(.caption)
                        Text(notes)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(fabric.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var swatch: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.coulerCream)
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .overlay(
                Text("No image")
                    .foregroundStyle(.secondary)
                    .opacity(fabric.imageUrl == nil ? 1 : 0)
            )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(fabric.name).font(.title2).fontWeight(.bold)
            Text(fabric.material).foregroundStyle(.secondary)
        }
    }

    private var metadataRow: some View {
        HStack(spacing: 12) {
            pill(label: "Weight", value: fabric.weight.rawValue.capitalized)
        }
    }

    private func pill(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption2).foregroundStyle(.coulerGray)
            Text(value).font(.footnote).fontWeight(.semibold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.coulerCream))
    }
}


