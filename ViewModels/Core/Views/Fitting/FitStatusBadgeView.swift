//
//  FitStatusBadgeView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct FitStatusBadgeView: View {
    let status: Garment.FittingStatus
    
    var body: some View {
        Text(label)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(textColor)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(backgroundColor)
                )
    }

    private var label: String {
        switch status {
        case .needsWork: return "Needs Work"
        case .pending: return "Pending"
        case .approved: return "Approved"
        }
    }
    
    private var backgroundColor: Color {
        switch status {
        case .needsWork: return Color(red: 0.96, green: 0.71, blue: 0.62)
        case .pending: return Color(red: 0.85, green: 0.78, blue: 0.55)
        case .approved: return Color(red: 0.69, green: 0.81, blue: 0.69)
        }
    }
    
    private var textColor: Color {
        Color(red:20/255, green:18/255, blue: 18/255)
    }
}


#Preview("Three in a row") {
    HStack(spacing: 12) {
        FitStatusBadgeView(status: .needsWork)
        FitStatusBadgeView(status: .pending)
        FitStatusBadgeView(status: .approved)
    }
    .padding(40)

}


