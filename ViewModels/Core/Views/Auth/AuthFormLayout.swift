//
//  AuthFormLayout.swift
//  Atelier
//
//  HiFi card, fields, and pill buttons shared by Login and Register.
//

import SwiftUI

// Card

struct AuthFormCard<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ViewBuilder var content: () -> Content

    private var maxCardWidth: CGFloat { horizontalSizeClass == .regular ? 480 : 420 }
    private var cardPadding: CGFloat { horizontalSizeClass == .regular ? 40 : 28 }

    var body: some View {
        content()
            .frame(maxWidth: maxCardWidth)
            .padding(cardPadding)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(AuthFormColors.card)
            )
            .shadow(color: Color.black.opacity(0.1), radius: 24, x: 0, y: 10)
    }
}

//divder

struct AuthFormDivider: View {
    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(AuthFormColors.divider)
                .frame(height: 1)
                .frame(maxWidth: .infinity)
            Color.clear
                .frame(width: 28)
            Rectangle()
                .fill(AuthFormColors.divider)
                .frame(height: 1)
                .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 6)
    }
}

// field

struct AuthFormFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.subheadline)
            .foregroundStyle(AuthFormColors.ink)
            .tint(AuthFormColors.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(AuthFormColors.inputFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.04), lineWidth: 1)
            )
    }
}

extension View {
    func authFormField() -> some View {
        modifier(AuthFormFieldStyle())
    }
}

//Buttons

struct AuthPrimaryPillButton: View {
    let title: String
    var disabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .textCase(.lowercase)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .background(
            Capsule()
                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 4)

        )
        .disabled(disabled)
    }
}

struct AuthSecondaryPillButton: View {
    let title: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .textCase(.lowercase)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(AuthFormColors.ink)
        }
        .buttonStyle(.plain)
        .background(
            Capsule()
                .strokeBorder(AuthFormColors.secondaryStroke, lineWidth: 1.2)
        )
    }
}

// Login “continue to log in”: matches secondary (outline) until both fields are filled, then solid black.
struct AuthLoginContinueButton: View {
    let title: String
    var isReadyToSubmit: Bool
    var actionDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .textCase(.lowercase)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(isReadyToSubmit ? Color.white : AuthFormColors.ink)
        }
        .buttonStyle(.plain)
        .background(
            Capsule()
                .fill(isReadyToSubmit ? AuthFormColors.ink : Color.white)
        )
        .overlay {
            if !isReadyToSubmit {
                Capsule()
                    .strokeBorder(AuthFormColors.secondaryStroke, lineWidth: 1.2)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: isReadyToSubmit)
        .disabled(actionDisabled)
        .opacity(
            !isReadyToSubmit && actionDisabled ? 0.55 : 1
        )
    }
}

// NavigationLink that looks like the secondary pill
struct AuthSecondaryPillLink<Destination: View>: View {
    let title: String
    @ViewBuilder var destination: () -> Destination

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            Text(title)
                .font(.subheadline.weight(.medium))
                .textCase(.lowercase)
                .frame(maxWidth: .infinity, minHeight: 52)
                .foregroundStyle(AuthFormColors.ink)
        }
        .buttonStyle(.plain)
        .background(
            Capsule()
                .strokeBorder(AuthFormColors.secondaryStroke, lineWidth: 1.2)
        )
    }
}

//Colors
enum AuthFormColors {
    static let page = Color(red: 249 / 255, green: 246 / 255, blue: 241 / 255)
    static let card = Color.white
    static let inputFill = Color(red: 235 / 255, green: 228 / 255, blue: 216 / 255) // ~#EBE4D8
    static let ink = Color(red: 20 / 255, green: 18 / 255, blue: 18 / 255)
    static let muted = Color(red: 120 / 255, green: 115 / 255, blue: 108 / 255)
    static let placeholder = Color(red: 150 / 255, green: 142 / 255, blue: 132 / 255)
    static let divider = Color.black.opacity(0.12)
    static let secondaryStroke = Color.black.opacity(0.18)
}
