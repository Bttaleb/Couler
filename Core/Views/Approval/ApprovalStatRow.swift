//
//  ApprovalStatRow.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/5/26.
//
//row at the top


import SwiftUI

struct ApprovalStatRow: View {
    let total: Int
    let approved: Int
    let needsWork: Int
    let pending: Int

    var body: some View {
        HStack(spacing: 0) {
            cell(value: total, label: "Total Looks")
            divider
            cell(value: approved, label: "Approved")
            divider
            cell(value: needsWork, label: "Needs Work")
            divider
            cell(value: pending, label: "Pending")
        }
        .padding(.vertical, 18)
        .fontWeight(.semibold)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white)
        )
    }


    private func cell(value: Int, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(value)")
                .font(.system(size: 32, weight: .bold))
                .fontWidth(.expanded)
                .foregroundStyle(AuthFormColors.ink)

            Text(label)
                .font(.caption)
                .foregroundStyle(AuthFormColors.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
    }

    private var divider: some View {
        Rectangle()
            .fill(AuthFormColors.muted.opacity(0.2))
            .frame(width: 1, height: 44)
    }
}

#Preview() {
    ApprovalStatRow(total: 1, approved: 1, needsWork: 0, pending: 0)
        .padding(24)
        .background(AuthFormColors.page)
}
