//
//  MainHeader.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI
import TipKit

struct MainHeaderView: View {
    /// Shown trailing in the pipeline header — pass `Collection.season` or a fallback label.
    let seasonDisplay: String
    let steps = ["Story", "Design", "Fabrics", "Fitting", "Approval"]

    @Binding var currentStep: Int
    let showLogoButton: Bool
    @Environment(\.dismiss) private var dismiss
    private let returnTip = FabricViewTip()

    var body: some View {
        GeometryReader { geo in
            let usable = geo.size.width
            /// Wide enough for five stages on iPad; grows with screen but leaves room for wordmark + season.
            let stepperWidth = min(min(max(usable * 0.58, 300), usable - 168), 720)

            ZStack {
                Color.white
                    .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 3)

                HStack(spacing: 12) {
                    coulerLogo
                        .popoverTip(showLogoButton ? returnTip : nil, arrowEdge: . leading)
                        .tipBackgroundInteraction(.enabled)
                    
                    Spacer(minLength: 8)

                    Text(seasonDisplay)
                        .font(.system(size: 15, weight: .regular))
                        .tracking(1)
                        .foregroundStyle(Color.gray.opacity(0.82))
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 156, alignment: .trailing)
                }
                .padding(.horizontal, 20)

                // Centered independently of logo / season width (matches hi-fi mocks).
                CenteredPipelineStepper(
                    steps: steps,
                    currentStep: $currentStep,
                    layoutWidth: stepperWidth
                )
            }
        }
        .frame(height: 88)
    }

    private var coulerLogo: some View {
        Button {
            FabricViewTip().invalidate(reason: .actionPerformed)
            dismiss()
        } label: {
            CoulerWordmark(markSize: 22, couToLerSpacing: -4)
                .frame(width: 78, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(WordmarkButtonStyle())
        .accessibilityLabel("Back to collections")
        .accessibilityHint("Returns to the collections list")
    }
}

// MARK: - Centered stepper (no ScrollView)

private struct CenteredPipelineStepper: View {
    let steps: [String]
    @Binding var currentStep: Int
    let layoutWidth: CGFloat

    private let pillHeight: CGFloat = 22
    private let connectorHeight: CGFloat = 5

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(steps.indices, id: \.self) { index in
                stepColumn(index)

                if index < steps.count - 1 {
                    connector(isCompleted: index < currentStep)
                }
            }
        }
        .frame(width: layoutWidth)
    }

    private func stepColumn(_ index: Int) -> some View {
        let isCurrent = index == currentStep
        let isPast = index < currentStep
        let labelWeight: Font.Weight = isCurrent ? .semibold : .medium

        return VStack(spacing: 10) {
            Capsule()
                .fill(isPast || isCurrent ? Color.black : Color(.systemGray4))
                .frame(height: pillHeight)
                .shadow(color: isCurrent ? Color.black.opacity(0.08) : .clear, radius: 2, y: 1)

            Text(steps[index])
                .font(.system(size: 13, weight: labelWeight))
                .foregroundStyle(isCurrent ? Color.primary : Color.gray.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                currentStep = index
            }
        }
    }

    private func connector(isCompleted: Bool) -> some View {
        Rectangle()
            .fill(isCompleted ? Color.black : Color(.systemGray4))
            .frame(height: connectorHeight)
            .frame(width: 24)
            .padding(.bottom, 24)
    }
}

#Preview {
    @Previewable @State var currentStep = 0
    NavigationStack {
        MainHeaderView(seasonDisplay: "FW26 Collection", currentStep: $currentStep, showLogoButton: false)
            .frame(height: 88)
    }
}
