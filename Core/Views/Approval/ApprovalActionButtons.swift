//
//  ApprovalActionButtons.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/5/26.
//

import SwiftUI

struct ApprovalActionButtons: View {
    var onMarkApproved: () -> Void = {}
    var onMarkNeedsWork: () -> Void = {}
    var onShare: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            // Primary — black pill
            Button(action: onMarkApproved) {
                Text("Mark Approved")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(AuthFormColors.ink))
            }
            .buttonStyle(.plain)

            // Secondary — tan pill
            Button(action: onMarkNeedsWork) {
                Text("Needs Work")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AuthFormColors.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(AuthFormColors.inputFill))
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview() {
    ApprovalActionButtons(
        onMarkApproved: { print("approved") },
        onMarkNeedsWork: { print("needs work") },
        onShare: { print("share") }
    )
    .padding(20)
    .background(AuthFormColors.page)
}
