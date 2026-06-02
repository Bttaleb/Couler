//
//  ProfileOverlayView.swift
//  Atelier
//
//  Centered profile modal for the collections header (person icon).
//

import SwiftUI

private enum ProfileOverlayStep: Equatable {
    case main
    case changePassword
    case privacyPolicy
}

struct ProfileOverlayView: View {
    @Environment(AuthManager.self) private var authManager
    @Binding var isPresented: Bool

    @State private var step: ProfileOverlayStep = .main
    @State private var showDeleteConfirmation = false
    @State private var profileSummary: ProfileCredentialSummary?
    @State private var loadError: String?

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var passwordBanner: String?
    @State private var isUpdatingPassword = false

    @State private var deletionError: String?
    @State private var showDeletionError = false

    private let destructiveTint = Color(red: 155 / 255, green: 48 / 255, blue: 46 / 255)

    private var profileTitleTracking: CGFloat { 26 * 0.2 }

    var body: some View {
        AuthFormCard {
            VStack(alignment: .leading, spacing: 0) {
                topChrome
                    .padding(.bottom, 16)

                switch step {
                case .main:
                    mainBody
                case .changePassword:
                    changePasswordBackRow
                        .padding(.bottom, 10)
                    changePasswordBody
                case .privacyPolicy:
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            privacyPolicyBackRow
                                .padding(.bottom, 10)
                            privacyPolicyBody
                        }
                    }
                    .frame(maxHeight: 520)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(deleteAccountDialog)
        .alert("Delete account", isPresented: $showDeletionError, actions: {
            Button("OK", role: .cancel) { deletionError = nil }
        }, message: {
            Text(deletionError ?? "")
        })
        .animation(.easeOut(duration: 0.22), value: step)
        .task { await loadSummary() }
        .onDisappear {
            resetTransientState()
        }
    }

    private var topChrome: some View {
        HStack(alignment: .top) {
            CoulerWordmark(markSize: 18, couToLerSpacing: -4)
            Spacer()
            Button {
                isPresented = false
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuthFormColors.ink)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AuthFormColors.inputFill))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close profile")
        }
    }

    private var mainBody: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("PROFILE")
                .font(.system(size: 28, weight: .bold, design: .default))
                .fontWidth(.expanded)
                .tracking(profileTitleTracking)
                .foregroundStyle(AuthFormColors.ink)
                .frame(maxWidth: .infinity)

            if let loadError {
                Text(loadError)
                    .font(.caption)
                    .foregroundStyle(.red.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }

            VStack(alignment: .leading, spacing: 14) {
                sectionLabel("USERNAME")
                infoPill(profileSummary?.usernameDisplay ?? "…")

                Divider().opacity(0.2)

                sectionLabel("EMAIL")
                infoPill(profileSummary?.emailDisplay ?? "…")
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AuthFormColors.card)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(AuthFormColors.secondaryStroke.opacity(0.35), lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("ACCOUNT")
                navigationRow(
                    title: "Change Password",
                    icon: "lock.fill",
                    showsChevron: true
                ) {
                    passwordBanner = nil
                    step = .changePassword
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("SESSION")
                navigationRow(
                    title: "Log out",
                    icon: "lock.fill",
                    showsChevron: false,
                    tint: AuthFormColors.ink
                ) {
                    Task {
                        await authManager.signOut()
                        isPresented = false
                    }
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("REMOVE")
                navigationRow(
                    title: "Delete account",
                    icon: "trash.fill",
                    showsChevron: false,
                    tint: destructiveTint
                ) {
                    showDeleteConfirmation = true
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                sectionLabel("LEGAL")
                navigationRow(
                    title: "Privacy Policy",
                    icon: "doc.text.fill",
                    showsChevron: true
                ) {
                    step = .privacyPolicy
                }
            }
        }
    }

    private var privacyPolicyBackRow: some View {
        Button {
            step = .main
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                    .font(.footnote.weight(.semibold))
                Text("Profile")
                    .font(.footnote.weight(.medium))
            }
            .foregroundStyle(AuthFormColors.ink)
        }
        .buttonStyle(.plain)
    }

    private var privacyPolicyBody: some View {
        LegalDocumentContent(
            title: "PRIVACY POLICY",
            url: LegalLinks.privacyPolicyURL
        )
    }

    private var changePasswordBackRow: some View {
        Button {
            step = .main
            passwordBanner = nil
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                    .font(.footnote.weight(.semibold))
                Text("Profile")
                    .font(.footnote.weight(.medium))
            }
            .foregroundStyle(AuthFormColors.ink)
        }
        .buttonStyle(.plain)
    }

    private var changePasswordBody: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("CHANGE PASSWORD")
                .font(.system(size: 24, weight: .bold, design: .default))
                .fontWidth(.expanded)
                .tracking(profileTitleTracking)
                .foregroundStyle(AuthFormColors.ink)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)

            if let passwordBanner {
                Text(passwordBanner)
                    .font(.caption)
                    .foregroundStyle(Color.red.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }

            SecureField("current password", text: $currentPassword)
                .authFormField()
                .textContentType(.password)
                .autocorrectionDisabled()

            SecureField("new password", text: $newPassword)
                .authFormField()
                .textContentType(.newPassword)
                .autocorrectionDisabled()

            SecureField("confirm new password", text: $confirmPassword)
                .authFormField()
                .textContentType(.newPassword)
                .autocorrectionDisabled()

            Button {
                Task { await submitPasswordChange() }
            } label: {
                Text("Update Password")
                    .font(.subheadline.weight(.semibold))
                    .textCase(.lowercase)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .foregroundStyle(Color.white)
            }
            .buttonStyle(.plain)
            .background(
                Capsule()
                    .fill(canSubmitPasswordChange ? Color.black : Color.black.opacity(0.35))
            )
            .disabled(!canSubmitPasswordChange || isUpdatingPassword)
            .overlay {
                if isUpdatingPassword {
                    ProgressView().tint(.white)
                }
            }
        }
    }

    private var canSubmitPasswordChange: Bool {
        !currentPassword.isEmpty && !newPassword.isEmpty && !confirmPassword.isEmpty
    }

    private var deleteAccountDialog: some View {
        Group {
            if showDeleteConfirmation {
                ZStack {
                    Color.black.opacity(0.14)

                    VStack(alignment: .leading, spacing: 16) {
                        Text("Delete account")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AuthFormColors.ink)
                        Text("This will permanently remove your collections, fabrics, and fitting notes.")
                            .font(.caption)
                            .foregroundStyle(AuthFormColors.muted)
                            .fixedSize(horizontal: false, vertical: true)

                        HStack(spacing: 12) {
                            Button {
                                showDeleteConfirmation = false
                            } label: {
                                Text("Cancel")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AuthFormColors.ink)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .background(
                                        Capsule().fill(AuthFormColors.inputFill.opacity(0.9))
                                    )
                            }
                            .buttonStyle(.plain)

                            Button {
                                Task { await runAccountDeletion() }
                            } label: {
                                Text("Continue")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.white)
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .background(
                                        Capsule().fill(destructiveTint)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: 320)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(AuthFormColors.card)
                    )
                    .shadow(color: Color.black.opacity(0.14), radius: 20, x: 0, y: 8)
                }
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .tracking(2)
            .textCase(.uppercase)
            .foregroundStyle(AuthFormColors.muted)
    }

    private func infoPill(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.medium))
            .foregroundStyle(AuthFormColors.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Capsule(style: .continuous)
                    .fill(AuthFormColors.inputFill)
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
            )
    }

    private func navigationRow(
        title: String,
        icon: String,
        showsChevron: Bool,
        tint: Color = AuthFormColors.ink,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(tint)
                Spacer(minLength: 8)
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(AuthFormColors.muted)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(AuthFormColors.secondaryStroke.opacity(0.35), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private func loadSummary() async {
        loadError = nil
        do {
            profileSummary = try await authManager.loadProfileCredentialSummary()
        } catch {
            profileSummary = nil
            loadError = error.localizedDescription
        }
    }

    private func submitPasswordChange() async {
        passwordBanner = nil
        isUpdatingPassword = true
        defer { isUpdatingPassword = false }
        do {
            try await authManager.changePasswordWithValidation(
                currentPassword: currentPassword,
                newPassword: newPassword,
                confirmPassword: confirmPassword
            )
            currentPassword = ""
            newPassword = ""
            confirmPassword = ""
            step = .main
            await loadSummary()
        } catch {
            passwordBanner = error.localizedDescription
        }
    }

    private func runAccountDeletion() async {
        showDeleteConfirmation = false
        do {
            try await authManager.deleteAccountThroughBackendIfAvailable()
        } catch {
            deletionError = error.localizedDescription
            showDeletionError = true
        }
    }

    private func resetTransientState() {
        step = .main
        showDeleteConfirmation = false
        passwordBanner = nil
        currentPassword = ""
        newPassword = ""
        confirmPassword = ""
    }
}

#Preview {
    ZStack {
        AuthFormColors.page
            .ignoresSafeArea()

        GeometryReader { geo in
            ZStack {
                ProfileOverlayView(isPresented: .constant(true))
                    .environment(AuthManager(service: SupabaseAuthService()))
                    .frame(maxWidth: min(geo.size.width - 48, 420))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
