//
//  MemoryRow.swift
//  143MemoryLane
//

import SwiftUI

struct MemoryRow: View {
    let memory: Memory

    var body: some View {
        HStack {
            Text(memory.formattedTime)
                .font(.caption)
                .foregroundColor(.memoryMuted)
                .frame(width: 50, alignment: .leading)

            VStack(alignment: .leading) {
                Text(memory.title)
                    .font(.headline)
                    .foregroundColor(memory.isImportant ? .memoryImportant : .white)
                    .shadow(color: Color.black.opacity(0.25), radius: 1, y: 1)

                Text(memory.category.rawValue)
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
        .memoryDepthCard(cornerRadius: 12, emphasized: memory.isImportant)
        .padding(.horizontal)
    }
}
