//
//  AuthBranding.swift
//  Atelier
//
//  Shared “COU / LER” wordmark and colors for the welcome + sign-in flow.
//

import SwiftUI

enum AuthBranding {
    static let page = Color(red: 249 / 255, green: 246 / 255, blue: 241 / 255)
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let field = Color.white
    static let fieldStroke = Color.black.opacity(0.08)
    static let hint = Color(red: 153 / 255, green: 148 / 255, blue: 140 / 255)
}

struct CoulerWordmark: View {
    var markSize: CGFloat = 20
    var couToLerSpacing: CGFloat = -1

    private var lerInterLetter: CGFloat { markSize * 0.2 }

    var body: some View {
        VStack(spacing: couToLerSpacing) {
            Text("COU")
                .font(.system(size: markSize, weight: .bold, design: .default))
                .fontWidth(.expanded)
                .tracking(2)
                .foregroundStyle(AuthBranding.ink)

            HStack(spacing: lerInterLetter) {
                ForEach(["L", "E", "R"], id: \.self) { ch in
                    Text(ch)
                        .font(.system(size: markSize, weight: .bold, design: .default))
                        .fontWidth(.expanded)
                        .tracking(1)
                        .foregroundStyle(AuthBranding.ink)
                }
            }
        }
    }
}

struct LoginHint: View {
    var hintSize: CGFloat = 15

    var body: some View {
        Text("TAP TO LOGIN")
            .font(.system(size: hintSize, weight: .medium, design: .default))
            .foregroundStyle(AuthBranding.hint)
            .tracking(2)
            
    }
}

struct WordmarkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Avoid dimming opacity on press — it reads as a “flash” right before the screen change
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
