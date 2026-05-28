//
//  LookTabBar.swift
//  Atelier
//
//  Created by Abdallah Hussein on 4/28/26.
//

import SwiftUI


struct LookTabBar: View {
    let looks: [Look]
    let activeLookId: UUID?
    var onSelect: (Look) -> Void = { _ in}
    
    
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(looks) { look in
                    LookTab(
                        title: look.name,
                        isActive: look.id == activeLookId,
                        action: { onSelect(look) }
                    )
                }
                .padding(.horizontal, 2)
            }
        }
    }
    
    private struct LookTab: View {
        let title: String
        let isActive: Bool
        let action: () -> Void
        
        
        var body: some View {
            Button(action: action) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(isActive ? .white : AuthFormColors.ink)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(isActive ? AuthFormColors.ink : AuthFormColors.inputFill)
                    )
            }
            .buttonStyle(.plain)
        }
    }
    
}

//Previews
#Preview {
    let looks = (1...20).map {
        Look(collectionId: UUID(), name: "Look 0\($0)")
    }
    return LookTabBar (
        looks: looks,
        activeLookId: looks.first?.id,
        onSelect: {print("Selected:", $0.name) }
    )
    .padding()
    .background(AuthFormColors.page)
}

//
//#Preview {
//    let looks = (1...12).map { i in Look(collectionId: UUID(), name: )
//    }
//    return LookTabBar (
//        looks: looks,
//        activeLookId: looks.first?.id,
//        onSelect: {print("Selected:", $0.name) }
//    )
//    .padding()
//    .background(AuthFormColors.page)
//}
