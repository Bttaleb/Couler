//
//  FabricFilterSheet.swift
//  Atelier
//
//  Created by Abdallah Hussein on 5/4/26.
//
// top right filter button with more capabitilies for custom fabrics


import SwiftUI

struct FabricsFilterSheet: View {
    let allFabrics: [Fabric]
    @Binding var selectedMaterials: Set<String>
    @Binding var selectedWeights: Set<Fabric.FabricWeight>
    var onShowResults: () -> Void = {}
    
    @State private var isOtherExpanded = false
    
    private static let standardMaterials = [
        "Wool", "Silk", "Cotton", "Linen", "Leather", "Denim"
    ]
    
    var body: some View {
        VStack{}
    }
    
}
