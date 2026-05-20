//
//  LoginView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focused: Field?
    var onBackToHome: (() -> Void)?

    private enum Field: Hashable {
        case email, password
    }

    private var loginTitleTracking: CGFloat { 28 * 0.2 }

    private var pageHorizontalPadding: CGFloat {
        horizontalSizeClass == .regular ? 48 : 24
    }

    private var isFormComplete: Bool {
        !email.isEmpty && !password.isEmpty
    }

    private var loginContentEstimate: CGFloat { 620 }

    private func verticalGutter(available: CGFloat) -> CGFloat {
        max(20, (available - loginContentEstimate) * 0.5)
    }

    init(onBackToHome: (() -> Void)? = nil) {
        self.onBackToHome = onBackToHome
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AuthFormColors.page
                    .ignoresSafeArea()

                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: 0) {
                            Color.clear
                                .frame(height: verticalGutter(available: proxy.size.height))
                            loginCard
                                .padding(.horizontal, pageHorizontalPadding)
                            Color.clear
                                .frame(height: verticalGutter(available: proxy.size.height))
                        }
                        .frame(minWidth: proxy.size.width)
                    }
                }
            }
            .toolbar {
                if let onBack = onBackToHome {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { onBack() } label: {
                            Label("Back", systemImage: "chevron.left")
                        }
                        .tint(AuthFormColors.ink)
                    }
                }
            }
        }
        
    }

    @ViewBuilder
    private var loginCard: some View {
        let markSize: CGFloat = horizontalSizeClass == .regular ? 24 : 22

        AuthFormCard {
            VStack(alignment: .center, spacing: 0) {
                CoulerWordmark(markSize: markSize, couToLerSpacing: -1)
                    .padding(.bottom, 24)

                Text("LOGIN")
                    .font(.system(size: 36, weight: .bold, design: .default))
                    .fontWidth(.expanded)
                    .tracking(loginTitleTracking)
                    .foregroundStyle(AuthFormColors.ink)
                    .padding(.bottom, 24)

                Text("Log in to your account and continue managing your collections.")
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
                        prompt: Text("Enter your E-mail address")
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
                    .onSubmit { focused = .password }

                    SecureField(
                        "Password", text: $password,
                        prompt: Text("Enter your Password")
                            .foregroundStyle(AuthFormColors.placeholder)
                            .fontWeight(.light)
                    )
                    .textContentType(.password)
                    .focused($focused, equals: .password)
                    .authFormField()
                    .submitLabel(.go)
                    .onSubmit { if isFormComplete { signIn() } }
                }
                .padding(.bottom, 12)

                if let err = authManager.error {
                    Text(AuthLoginUserMessage.message(for: err))
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.red.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                        .padding(.bottom, 16)
                        .accessibilityIdentifier("loginErrorMessage")
                }

                AuthLoginContinueButton(
                    title: "Continue to Log In",
                    isReadyToSubmit: isFormComplete,
                    actionDisabled: !isFormComplete
                ) {
                    signIn()
                }

                AuthFormDivider()
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                AuthSecondaryPillLink(title: "Create Account") {
                    RegisterView()
                }
            }
            .frame(maxWidth: .infinity)
            .onChange(of: email) { _, _ in authManager.dismissAuthError() }
            .onChange(of: password) { _, _ in authManager.dismissAuthError() }
        }
    }

    private func signIn() {
        authManager.dismissAuthError()
        Task {
            await authManager.login(
                withEmail: email,
                password: password
            )
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthManager(service: SupabaseAuthService()))
}
