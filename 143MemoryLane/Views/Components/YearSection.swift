//
//  YearSection.swift
//  143MemoryLane
//

import SwiftUI

struct YearSection: View {
    let year: MemoryYear
    let memories: [Memory]
    var onSelectMemory: (Memory) -> Void
    var onExportYear: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(year.year)")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.memoryImportant)

                Spacer()

                Button {
                    onExportYear(year.year)
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.body.weight(.semibold))
                        .foregroundColor(.memoryImportant)
                        .frame(width: 40, height: 40)
                        .background(
                            Circle()
                                .fill(Color.memoryImportant.opacity(0.12))
                                .shadow(color: Color.black.opacity(0.35), radius: 6, y: 3)
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.memoryImportant.opacity(0.45), lineWidth: 1)
                        )
                }
                .accessibilityLabel("Export year as PDF")
            }
            .padding(.horizontal)

            ForEach(memories) { memory in
                MemoryRow(memory: memory)
                    .onTapGesture {
                        onSelectMemory(memory)
                    }
            }
        }
    }
}
