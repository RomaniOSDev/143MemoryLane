//
//  CalendarDayCell.swift
//  143MemoryLane
//

import SwiftUI

struct CalendarDayCell: View {
    let date: Date
    let hasMemory: Bool
    let memoryCount: Int
    let isImportant: Bool

    private var calendar: Calendar { Calendar.current }

    var body: some View {
        VStack(spacing: 6) {
            Text("\(calendar.component(.day, from: date))")
                .font(.caption)
                .fontWeight(hasMemory ? .semibold : .regular)
                .foregroundColor(hasMemory ? .memoryImportant : .memoryMuted)
                .shadow(color: hasMemory ? Color.memoryImportant.opacity(0.35) : .clear, radius: 3, y: 0)

            if hasMemory {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                isImportant ? Color.memoryImportant : Color.memoryMuted.opacity(0.9),
                                (isImportant ? Color.memoryImportant : Color.memoryMuted).opacity(0.4)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 6
                        )
                    )
                    .frame(width: 6, height: 6)
                    .shadow(color: Color.black.opacity(0.45), radius: 3, y: 2)
            }

            if memoryCount > 1 {
                Text("\(memoryCount)")
                    .font(.caption2)
                    .foregroundColor(.memoryMuted)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    hasMemory
                        ? Color.memoryImportant.opacity(0.1)
                        : Color.clear
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.white.opacity(hasMemory ? 0.12 : 0), lineWidth: 1)
        )
    }
}
