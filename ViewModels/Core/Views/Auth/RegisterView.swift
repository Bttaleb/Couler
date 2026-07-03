//
//  RegisterView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var confirmedPassword = ""
    @FocusState private var focused: Field?

    private enum Field: Hashable {
        case email, username, password, confirmedPassword
    }

    // Computed — mutating @State on every keystroke was forcing the
    // SecureField subtree to rebuild and dropping focus after one character.
    private var passwordsMatch: Bool {
        !password.isEmpty && password == confirmedPassword
    }

    private var showsMatchIndicator: Bool {
        !password.isEmpty && !confirmedPassword.isEmpty
    }

    private var registerContentEstimate: CGFloat { 800 }

    private func verticalGutter(available: CGFloat) -> CGFloat {
        max(20, (available - registerContentEstimate) * 0.5)
    }

    private var registerTitleTracking: CGFloat { 36 * 0.2 }

    private var pageHorizontalPadding: CGFloat {
        horizontalSizeClass == .regular ? 48 : 24
    }


    private var canSubmit: Bool {
        !email.isEmpty && !username.isEmpty && !password.isEmpty && !confirmedPassword.isEmpty
            && password == confirmedPassword
    }

    var body: some View {
        ZStack {
            AuthFormColors.page
                .ignoresSafeArea()

            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        Color.clear
                            .frame(height: verticalGutter(available: proxy.size.height))
                        registerCard
                            .padding(.horizontal, pageHorizontalPadding)
                        Color.clear
                            .frame(height: verticalGutter(available: proxy.size.height))
                    }
                    .frame(minWidth: proxy.size.width)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    @ViewBuilder
    private var registerCard: some View {
        let markSize: CGFloat = horizontalSizeClass == .regular ? 24 : 22

        AuthFormCard {
            VStack(alignment: .center, spacing: 0) {
                CoulerWordmark(markSize: markSize, couToLerSpacing: -1)
                    .padding(.bottom, 24)

                Text("REGISTER")
                    .font(.system(size: 36, weight: .bold, design: .default))
                    .fontWidth(.expanded)
                    .tracking(registerTitleTracking)
                    .foregroundStyle(AuthFormColors.ink)
                    .padding(.bottom, 24)

                Text("Create an account to start creating your first collection.")
                    .font(.caption)
                    .fontWeight(.light)
                    .lineSpacing(3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(AuthFormColors.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 32)

                VStack(spacing: 30) {
                    TextField(
                        "Email", text: $email,
                        prompt: Text("Enter E-mail address")
                            .foregroundStyle(AuthFormColors.placeholder)
                            .fontWeight(.light)
                    )
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused, equals: .email)
                    .authFormField()
                    .submitLabel(.next)
                    .onSubmit { focused = .username }

                    TextField(
                        "Username", text: $username,
                        prompt: Text("Enter a username")
                            .foregroundStyle(AuthFormColors.placeholder)
                            .fontWeight(.light)
                    )
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused, equals: .username)
                    .authFormField()
                    .submitLabel(.next)
                    .onSubmit { focused = .password }

                    // Use TextField (not SecureField) for passwords and
                    // obscure visually with a bullet overlay. SecureField
                    // has unfixable focus bugs when used as the first
                    // secure field in a multi-field form. TextField has
                    // none of those issues — same machinery as the email
                    // and username fields above.
                    obscuredField(
                        text: $password,
                        placeholder: "Enter Password",
                        field: .password,
                        submit: .next,
                        onCommit: { focused = .confirmedPassword }
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        obscuredField(
                            text: $confirmedPassword,
                            placeholder: "Confirm password",
                            field: .confirmedPassword,
                            submit: .go,
                            onCommit: { if canSubmit { signUp() } }
                        )

                        matchStatusLine
                    }
                }
                .padding(.bottom, 28)

                AuthLoginContinueButton(
                    title: "create account",
                    isReadyToSubmit: canSubmit,
                    actionDisabled: !canSubmit
                ) {
                    signUp()
                }

                AuthFormDivider()
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                AuthSecondaryPillButton(title: "continue to log in") {
                    dismiss()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // A TextField with the typed text rendered transparent, and a Text
    // overlay of bullet characters showing the password length. Behaves
    // exactly like the email/username TextFields — just looks secure.
    @ViewBuilder
    private func obscuredField(
        text: Binding<String>,
        placeholder: String,
        field: Field,
        submit: SubmitLabel,
        onCommit: @escaping () -> Void
    ) -> some View {
        ZStack(alignment: .leading) {
            // Bullets layer — non-interactive, sits behind the text field.
            Text(String(repeating: "•", count: text.wrappedValue.count))
                .font(.subheadline)
                .foregroundStyle(AuthFormColors.ink)
                .opacity(text.wrappedValue.isEmpty ? 0 : 1)
                .allowsHitTesting(false)

            TextField(
                "", text: text,
                prompt: Text(placeholder)
                    .foregroundStyle(AuthFormColors.placeholder)
                    .fontWeight(.light)
            )
            .foregroundStyle(.clear)        // hide typed characters
            .tint(AuthFormColors.ink)       // keep cursor visible
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .focused($focused, equals: field)
            .submitLabel(submit)
            .onSubmit(onCommit)
            .privacySensitive(true)         // redact in screen recording
        }
        .authFormField()
    }

    // Sibling, not overlay. The previous version put this inside an
    // `.overlay` on each SecureField. Because the overlay's content read
    // `password`/`confirmedPassword` (the values the SecureField is
    // mutating), every keystroke caused the overlay to re-resolve, which
    // re-attached the SecureField's bridged UITextField and dropped focus.
    // As a sibling under the confirm field, the indicator can rebuild
    // freely without touching the field.
    @ViewBuilder
    private var matchStatusLine: some View {
        if showsMatchIndicator {
            HStack(spacing: 6) {
                Image(systemName: passwordsMatch ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(passwordsMatch ? .green : .red)
                Text(passwordsMatch ? "Passwords match" : "Passwords don't match")
                    .font(.caption2)
                    .foregroundStyle(AuthFormColors.muted)
            }
            .padding(.leading, 4)
            .transition(.opacity)
        }
    }

    private func signUp() {
        Task {
            await authManager.signUp(
                withEmail: email,
                password: password
            )
        }
    }
}

#Preview {
    NavigationStack {
        RegisterView()
            .environment(AuthManager(service: SupabaseAuthService()))
    }
}
