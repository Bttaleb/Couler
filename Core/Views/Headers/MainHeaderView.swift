//
//  MainHeader.swift
//  Atelier
//
//  Created by Nyla Wilson on 4/20/26.
//

import SwiftUI

struct MainHeaderView: View {
    @AppStorage("season name") public var seasonName: String = ""
    let steps = ["Story", "Design", "Fabrics", "Fitting", "Approval"]
    let textLimit = 30
    @Binding var currentStep: Int
    
    var body: some View {
        ZStack {
            Color.white
                .edgesIgnoringSafeArea(.top)
                .frame(height: 80)
                .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 3)
            
            HStack (alignment: .center, spacing: 20) {
                NavigationStack {
                    HStack (alignment: .center) {
                        // LOGO
                        VStack (alignment: .leading, spacing: -4) {
                            Text("COU")
                            Text("LER")
                                .tracking(4)
                        } // vstack ending brace
                        .font(.system(size: 24, weight: .bold, design: .default).width(.expanded))
                        .frame(width: 85, alignment: .leading)
                        
                        // STEPPER
                        HStack {
                            ForEach(0..<steps.count - 1, id: \.self) { index in
                                if index == 0 {
                                    Spacer()
                                        .frame(width: 70)
                                } // if statement ending brace
                            } // for each ending brace
                        } // hstack ending brace
                        .padding(.top, -25)
                        
                        HStack (spacing: 0) {
                            ForEach(0..<steps.count, id: \.self) { index in
                                StepIndicatorView(
                                    title: steps[index],
                                    isCurrent: index == currentStep,
                                    isCompleted: index < currentStep
                                ) // step indicator view ending parenthesis
                                .zIndex(1)
                                .onTapGesture {
                                    withAnimation(.spring()) {
                                        currentStep = index
                                    } // with animation ending brace
                                } // on tap gesture ending brace
                                
                                if index < steps.count - 1 {
                                    ConnectorLine(isCompleted: index < currentStep)
                                        .zIndex(0)
                                } // if statement ending brace
                            } // for each ending brace
                        } // hstack ending brace
                        .frame(maxWidth: .infinity)
                        
                        Text(seasonName)
                            .font(.system(size: 18))
                            .tracking(1)
                            .frame(width: 160, alignment: .trailing)
                            .foregroundStyle(.gray)
                    } // hstack ending brace
                    .padding(.horizontal, 20)
                    .background(Color.white.edgesIgnoringSafeArea(.top))
                } // navstack ending brace
                .navigationBarBackButtonHidden()
            } // hstack ending brace
        } // zstack ending brace
    } // var body ending brace
    
    struct StepIndicatorView: View {
        let title: String
        let isCurrent: Bool
        let isCompleted: Bool

        var body: some View {
            VStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 13)
                    .fill(isCompleted || isCurrent ? Color.primary : Color.gray)
                    .frame(maxWidth: .infinity)
                    .frame(height: 25)
                    .scaleEffect(isCurrent ? 1.2 : 1.0)
                
                Text(title)
                    .font(.system(size: 15, weight: isCurrent ? .bold : .regular))
                    .foregroundColor(isCurrent ? .primary : .gray)
                    .lineLimit(1)
            } // vstack ending brace
            .frame(maxWidth: .infinity)
        } // var body ending brace
    } // step indicator struct ending brace

    struct ConnectorLine: View {
        let isCompleted: Bool
        
        var body: some View {
            Rectangle()
                .fill(isCompleted ? Color.primary : Color.gray)
                .frame(height: 8)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 30)
        } // var body ending brace
    } // connector line struct ending brace
} // struct ending brace


#Preview {
    @Previewable @State var currentStep = 0
    MainHeaderView(seasonName: "", currentStep: $currentStep)
}
