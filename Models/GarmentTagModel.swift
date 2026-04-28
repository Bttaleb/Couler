//
//  GarmentTagModel.swift
//  Atelier
//
//  Created by Emily Her on 4/28/26.
//

import SwiftUI

struct GarmentTagModel: View {
    
    let garments = ["Blazer","Sweater","Jeans","Jacket","Blouse","Hoodie","T-shirt","Polo","Cargo","Skirt","Dress","Sweatpants","Leggings","Shorts"]
    
    
    @State private var searchText: String = ""
    @State private var selectedGarments: [String] = []
    @State private var isShowingSelection = false
    
    
    var body: some View {
        NavigationStack {
            
        
//        Search text field
                    TextField("Search for a garment", text: $searchText)
                        .padding()
                        .background(Color(.systemGray5))
                        .cornerRadius(10)
                        .padding(.horizontal)
        
        List(sortedGarments(), id: \.self) { garment in
            
            HStack {
                
                Text(garment)
                
                Spacer()
                
                if selectedGarments.contains(garment) {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                }
            }
            .onTapGesture {
                if selectedGarments.contains(garment) {
                    selectedGarments.removeAll { $0 == garment }
                } else {
                    selectedGarments.append(garment)
                }
            }
            
        }
       

    }
            .listStyle(.plain)
            .padding()
    
}
        
    private func doSearch(for garment: String) -> [String] {
        let lowercasedSearch = garment.lowercased()
        return garments.filter {
            $0.lowercased()
            .contains(lowercasedSearch)}
    }
    private func sortedGarments() -> [String] {
        let base = searchText.isEmpty ? garments : doSearch(for: searchText)
        
        let selected = base.filter { selectedGarments.contains($0) }
        let unselected = base.filter { !selectedGarments.contains($0) }
        
        return selected + unselected
    }
    
}

#Preview {
    GarmentTagModel()
}
