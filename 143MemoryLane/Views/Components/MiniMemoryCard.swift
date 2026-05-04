//
//  MiniMemoryCard.swift
//  143MemoryLane
//

import SwiftUI

struct MiniMemoryCard: View {
    let memory: Memory

    var body: some View {
        HStack {
            Text(memory.category.emoji)
                .font(.title2)
                .shadow(color: Color.black.opacity(0.35), radius: 2, y: 1)

            VStack(alignment: .leading) {
                Text(memory.title)
                    .font(.headline)
                    .foregroundColor(memory.isImportant ? .memoryImportant : .white)
                    .shadow(color: Color.black.opacity(0.25), radius: 1, y: 1)

                Text(memory.formattedTime)
                    .font(.caption)
                    .foregroundColor(.memoryMuted)
            }

            Spacer()

            if memory.isImportant {
                Image(systemName: "star.fill")
                    .foregroundColor(.memoryImportant)
                    .font(.caption)
                    .shadow(color: Color.memoryImportant.opacity(0.45), radius: 4, y: 0)
            }
        }
        .padding()
        .memoryDepthCard(cornerRadius: 14, emphasized: memory.isImportant)
        .padding(.horizontal)
    }
}
