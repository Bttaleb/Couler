//
//  LoginView.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        NavigationStack   {
            VStack {
                Spacer()
                Image(.logo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .padding()
                
                VStack(spacing: 8) {
                    TextField("Enter your email", text: $email)
                        .autocapitalization(.none)
                        .font(.subheadline)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding(.horizontal, 24)
                    
                    SecureField("Enter your password", text: $password)
                        .font(.subheadline)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding(.horizontal, 24)
                }
                
                Button { signIn() } label: {
                    Text("Login")
                        .frame(width: 360, height: 48)
                        .font(.headline)
                        .background(.blue)
                        .cornerRadius(10)
                        .foregroundStyle(.white)
                }
                .padding(.vertical)
                
                Spacer()
                
                Divider()
                
                NavigationLink {
                    RegisterView()
                        .navigationBarBackButtonHidden()
                } label: {
                    HStack(spacing: 3) {
                        Text("Dont have an account?")
                        Text("Sign up")
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                }
                .padding(.vertical, 16)
            }
        }
    }
}

private extension LoginView {
    func signIn() {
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
 
