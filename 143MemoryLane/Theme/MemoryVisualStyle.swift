//
//  MemoryVisualStyle.swift
//  143MemoryLane
//

import SwiftUI

// MARK: - Gradients

enum MemoryGradients {
    /// Main screen backdrop — deep blue with subtle depth.
    static let screenBackdrop = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.22, blue: 0.52),
            Color.memoryBackground,
            Color(red: 0.0, green: 0.07, blue: 0.22)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Soft gold wash from the top corner (album warmth).
    static let ambientGoldGlow = RadialGradient(
        colors: [
            Color.memoryImportant.opacity(0.28),
            Color.memoryImportant.opacity(0.06),
            Color.clear
        ],
        center: UnitPoint(x: 0.92, y: 0.08),
        startRadius: 10,
        endRadius: 420
    )

    /// Vignette at bottom for depth.
    static let bottomVignette = LinearGradient(
        colors: [Color.clear, Color.black.opacity(0.42)],
        startPoint: .center,
        endPoint: .bottom
    )

    /// Raised card fill — slight light top, darker bottom (volume).
    static let cardVolume = LinearGradient(
        colors: [
            Color.white.opacity(0.11),
            Color.memoryImportant.opacity(0.07),
            Color.black.opacity(0.22)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Accent stroke for important / hero elements.
    static let rimLightStroke = LinearGradient(
        colors: [
            Color.white.opacity(0.35),
            Color.memoryImportant.opacity(0.55),
            Color.memoryMuted.opacity(0.45)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Primary CTA buttons.
    static let accentCTA = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.82, blue: 0.35),
            Color.memoryImportant,
            Color(red: 0.92, green: 0.58, blue: 0.05)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Large titles in gold tones.
    static let titleGold = LinearGradient(
        colors: [
            Color(red: 1.0, green: 0.88, blue: 0.45),
            Color.memoryImportant,
            Color(red: 0.95, green: 0.65, blue: 0.12)
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Screen chrome

struct MemoryScreenChrome: View {
    var body: some View {
        ZStack {
            MemoryGradients.screenBackdrop
            MemoryGradients.ambientGoldGlow
            MemoryGradients.bottomVignette
        }
        .ignoresSafeArea()
    }
}

// MARK: - Depth card modifier

struct MemoryDepthCardStyle: ViewModifier {
    var cornerRadius: CGFloat = 16
    /// Stronger rim + shadow (important memories, hero widgets).
    var emphasized: Bool = false

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(MemoryGradients.cardVolume)
                    // Inner top highlight (bevel)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.14), Color.clear],
                                startPoint: .top,
                                endPoint: UnitPoint(x: 0.5, y: 0.45)
                            )
                        )
                        .padding(1)
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        emphasized ? MemoryGradients.rimLightStroke : LinearGradient(
                            colors: [Color.white.opacity(0.22), Color.memoryMuted.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: emphasized ? 1.35 : 1
                    )
            )
            .shadow(color: Color.black.opacity(emphasized ? 0.55 : 0.4), radius: emphasized ? 18 : 12, x: 0, y: emphasized ? 10 : 6)
            .shadow(color: Color.memoryImportant.opacity(emphasized ? 0.22 : 0.12), radius: 6, x: 0, y: 0)
    }
}

/// Softer inset panels (search bar, editor sections).
struct MemoryInsetPanelStyle: ViewModifier {
    var cornerRadius: CGFloat = 14

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.06),
                                Color.memoryImportant.opacity(0.05),
                                Color.black.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func memoryScreenChrome() -> some View {
        background(MemoryScreenChrome())
    }

    func memoryDepthCard(cornerRadius: CGFloat = 16, emphasized: Bool = false) -> some View {
        modifier(MemoryDepthCardStyle(cornerRadius: cornerRadius, emphasized: emphasized))
    }

    func memoryInsetPanel(cornerRadius: CGFloat = 14) -> some View {
        modifier(MemoryInsetPanelStyle(cornerRadius: cornerRadius))
    }

    /// Large gold gradient title + soft shadow (screen headers).
    func memoryHeroTitleStyle() -> some View {
        self
            .font(.largeTitle)
            .bold()
            .foregroundStyle(MemoryGradients.titleGold)
            .shadow(color: Color.black.opacity(0.45), radius: 4, x: 0, y: 3)
    }

    /// Secondary gold headline.
    func memorySectionTitleStyle() -> some View {
        self
            .font(.headline)
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.memoryImportant, Color.memoryImportant.opacity(0.78)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: Color.black.opacity(0.35), radius: 2, x: 0, y: 2)
    }
}
