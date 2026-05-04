//
//  OnboardingFlowView.swift
//  143MemoryLane
//

import SwiftUI

private struct OnboardingPage {
    let symbol: String
    let title: String
    let message: String
}

struct OnboardingFlowView: View {
    @AppStorage("memoryLane.onboardingComplete") private var onboardingComplete = false
    @State private var pageIndex = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            symbol: "photo.on.rectangle.angled",
            title: "Capture what matters",
            message: "Save moments with photos and notes so nothing fades away."
        ),
        OnboardingPage(
            symbol: "calendar.badge.clock",
            title: "See patterns over time",
            message: "Browse by day, year, and trends to understand your journey."
        ),
        OnboardingPage(
            symbol: "bell.badge.fill",
            title: "Build a gentle habit",
            message: "Use reminders and reflection prompts to check in regularly."
        )
    ]

    var body: some View {
        ZStack {
            MemoryScreenChrome()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Skip") {
                        finishOnboarding()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }

                TabView(selection: $pageIndex) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        onboardingPageView(page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                pageIndicator

                primaryButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)
                    .padding(.top, 8)
            }
        }
    }

    private func onboardingPageView(_ page: OnboardingPage) -> some View {
        VStack(spacing: 28) {
            Spacer(minLength: 8)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.memoryImportant.opacity(0.35),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)

                Image(systemName: page.symbol)
                    .font(.system(size: 72, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.memoryImportant],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 12, x: 0, y: 6)
            }
            .padding(36)
            .memoryDepthCard(cornerRadius: 28, emphasized: true)

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(MemoryGradients.titleGold)

                Text(page.message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.white.opacity(0.82))
                    .padding(.horizontal, 8)
            }
            .padding(.horizontal, 20)

            Spacer(minLength: 24)
        }
        .padding(.horizontal, 20)
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { i in
                Capsule()
                    .fill(i == pageIndex ? Color.memoryImportant : Color.white.opacity(0.28))
                    .frame(width: i == pageIndex ? 22 : 8, height: 8)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: pageIndex)
            }
        }
        .padding(.vertical, 12)
    }

    private var primaryButton: some View {
        Button {
            if pageIndex < pages.count - 1 {
                withAnimation {
                    pageIndex += 1
                }
            } else {
                finishOnboarding()
            }
        } label: {
            Text(pageIndex < pages.count - 1 ? "Next" : "Get started")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .foregroundStyle(Color(red: 0.08, green: 0.12, blue: 0.28))
                .background(MemoryGradients.accentCTA)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.45), radius: 14, x: 0, y: 8)
                .shadow(color: Color.memoryImportant.opacity(0.25), radius: 6, x: 0, y: 0)
        }
        .buttonStyle(.plain)
    }

    private func finishOnboarding() {
        onboardingComplete = true
    }
}

#Preview {
    OnboardingFlowView()
}
