//
//  CollectionListVIew.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct CollectionListView: View {
    @State private var shouldPresentSheet = false
    @State private var navigateToStory = false
    var starredText = """
        Your most important
        collections, always within reach
        """
    var collectionsText = """
        All you collections in one place.
        Tap "+" to begin a new collection
        """
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.coulerCream
                    .ignoresSafeArea()
                
                
                VStack {
                    SearchHeaderView()
                    
                    VStack {
                        HStack {
                            Text("Starred")
                                .font(.system(size: 30, weight: .bold, design: .default).width(.expanded))
                            
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 40))
                            
                                .padding(.trailing, 990)
                            
                            Spacer()
                            
                        } // hstack ending brace
                        .padding(.leading, 80)
                        .frame(height: 190)
                    } // vstack ending brace
                    
                    VStack {
                        VStack (spacing: -50) {
                            Image("coulerFish")
                            
                            Text(starredText)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.gray)
                                .frame(height: 200)
                        } // vstack ending brace
                        HStack {
                            Text("Collections")
                                .font(.system(size: 30, weight: .bold, design: .default).width(.expanded))
                                .padding(.trailing, 1000)
                                .frame(height: 250)
                            
                            Button {
                                withAnimation {
                                    shouldPresentSheet = true
                                } // animation ending brace
                            } label : {
                                Image(systemName: "plus.circle")
                                    .font(.system(size: 30))
                                    .tint(.black)
                            } // add button ending brace
                        } // hstack ending brace
                        
                        Image("coulerFish")
                        
                        Text(collectionsText)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.gray)
                            .frame(height: 100)
                        
                        Spacer()
                        
                    } // vstack ending brace
                } // vstack ending brace
                .blur(radius: shouldPresentSheet ? 4 : 0)
                
                if shouldPresentSheet {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    NewCollectionPopup(
                        isPresented: $shouldPresentSheet,
                        onBegin: {
                            shouldPresentSheet = false
                            navigateToStory = true
                        },
                        collectionName: "",
                        designerName: "",
                        seasonName: ""
                    )
                        .frame(width: 990, height: 600)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(radius: 20)
                        .transition(.scale.combined(with: .opacity))
                        .zIndex(1)
                } // if statement ending brace
                
            } // zstack ending brace
            .navigationDestination(isPresented: $navigateToStory) {
                StoryView()
            } // nav destination ending brace
            .animation(.default, value: shouldPresentSheet)
        } // navstack ending brace
    } // var body ending brace
} // struct ending brace

#Preview {
    CollectionListView()
}
