//
//  DetailBox.swift
//  143MemoryLane
//

import SwiftUI

struct DetailBox: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(
                    LinearGradient(colors: [color, color.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                )
                .font(.title2)
                .shadow(color: color.opacity(0.4), radius: 4, y: 1)

            Text(value)
                .font(.caption)
                .foregroundColor(.memoryMuted)
                .multilineTextAlignment(.center)

            Text(title)
                .font(.caption2)
                .foregroundColor(.memoryMuted)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .memoryDepthCard(cornerRadius: 14, emphasized: false)
    }
}
