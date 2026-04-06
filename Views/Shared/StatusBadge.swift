//
//  StatusBadge.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct StatusBadge: View {
    var label: String
    var color: Color
    
    var body: some View {
        Text(label)
            .font(.caption).bold()
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color, in: Capsule())
    }
}
