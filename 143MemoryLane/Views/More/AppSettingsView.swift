//
//  AppSettingsView.swift
//  143MemoryLane
//

import StoreKit
import SwiftUI
import UIKit

struct AppSettingsView: View {
    var body: some View {
        ZStack {
            MemoryScreenChrome()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Support and legal")
                        .font(.subheadline)
                        .foregroundColor(.memoryMuted)

                    VStack(spacing: 12) {
                        settingsButton(title: "Rate us", systemImage: "star.fill") {
                            rateApp()
                        }

                        settingsButton(title: "Privacy", systemImage: "hand.raised.fill") {
                            openPrivacyPolicy()
                        }

                        settingsButton(title: "Terms", systemImage: "doc.text.fill") {
                            openTerms()
                        }
                    }
                }
                .padding()
                .memoryDepthCard(cornerRadius: 20, emphasized: false)
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.memoryBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func settingsButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.memoryImportant)
                    .frame(width: 28, alignment: .center)

                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundColor(.white)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.memoryMuted)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }

    private func openPrivacyPolicy() {
        if let url = AppExternalLink.privacyPolicy.url {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = AppExternalLink.termsOfUse.url {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    NavigationStack {
        AppSettingsView()
    }
}
