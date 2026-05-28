//
//  GarmentFittingStatusRow.swift
//  Atelier
//

import SwiftUI

/// Three status pills (Pending / Needs Work / Approved). Interactive in Fitting; read-only in Final Approval.
struct GarmentFittingStatusRow: View {
    let garmentName: String
    let selectedStatus: Garment.FittingStatus
    var isInteractive: Bool = true
    var onSelect: (Garment.FittingStatus) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overall Status — \(garmentName)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuthFormColors.ink)

            HStack(spacing: 10) {
                ForEach(Garment.FittingStatus.allCases, id: \.self) { status in
                    let isSelected = selectedStatus == status
                    Group {
                        if isInteractive {
                            Button {
                                onSelect(status)
                            } label: {
                                statusPill(status: status, isSelected: isSelected)
                            }
                            .buttonStyle(.plain)
                        } else {
                            statusPill(status: status, isSelected: isSelected)
                        }
                    }
                }
            }
            .padding(.vertical, 3)
            .allowsHitTesting(isInteractive)
        }
    }

    @ViewBuilder
    private func statusPill(status: Garment.FittingStatus, isSelected: Bool) -> some View {
        FitStatusBadgeView(status: status)
            .overlay {
                if isSelected {
                    Capsule()
                        .stroke(AuthFormColors.ink, lineWidth: 2)
                }
            }
            .padding(2)
    }
}
