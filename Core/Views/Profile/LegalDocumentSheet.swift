//
//  LegalDocumentSheet.swift
//  Atelier
//
//  Created by Abdallah Hussein on 6/2/26.
//

import SwiftUI
import WebKit

struct LegalWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct LegalDocumentContent: View {
    let title: String
    let url: URL

    private var titleTracking: CGFloat { 26 * 0.2 }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.system(size: 24, weight: .bold, design: .default))
                .fontWidth(.expanded)
                .tracking(titleTracking)
                .foregroundStyle(AuthFormColors.ink)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)

            LegalWebView(url: url)
                .frame(minHeight: 360)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(AuthFormColors.secondaryStroke.opacity(0.35), lineWidth: 1)
                )
        }
    }
}

#Preview {
    LegalDocumentContent(
        title: "PRIVACY POLICY",
        url: LegalLinks.privacyPolicyURL
    )
    .padding()
    .background(AuthFormColors.page)
}
