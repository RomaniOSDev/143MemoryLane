//
//  StatCard.swift
//  143MemoryLane
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: color.opacity(0.45), radius: 4, y: 0)
                Text(title)
                    .foregroundColor(.memoryMuted)
                    .font(.caption)
            }

            Text(value)
                .foregroundColor(.white)
                .font(.title2)
                .bold()
                .shadow(color: Color.black.opacity(0.35), radius: 2, x: 0, y: 1)
        }
        .padding()
        .frame(minWidth: 140, maxWidth: .infinity, alignment: .leading)
        .memoryDepthCard(cornerRadius: 14, emphasized: false)
    }
}
