//
//  MemoryCard.swift
//  143MemoryLane
//

import SwiftUI

struct MemoryCard: View {
    let memory: Memory

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if memory.localPhotoFileName != nil {
                MemoryPhotoStrip(memory: memory, maxHeight: 140, cornerRadius: 12)
            }

            HStack {
                Text(memory.category.emoji)
                    .font(.title2)
                    .shadow(color: Color.black.opacity(0.4), radius: 2, y: 1)

                VStack(alignment: .leading) {
                    HStack {
                        Text(memory.title)
                            .font(.headline)
                            .foregroundColor(memory.isImportant ? .memoryImportant : .white)
                            .shadow(color: Color.black.opacity(memory.isImportant ? 0.35 : 0.25), radius: 2, y: 1)

                        if memory.isImportant {
                            Image(systemName: "star.fill")
                                .foregroundColor(.memoryImportant)
                                .font(.caption)
                                .shadow(color: Color.memoryImportant.opacity(0.5), radius: 3, y: 0)
                        }
                        if memory.isFavorite {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.memoryImportant)
                                .font(.caption)
                                .shadow(color: Color.memoryImportant.opacity(0.45), radius: 3, y: 0)
                        }
                    }

                    Text(memory.formattedDate)
                        .font(.caption)
                        .foregroundColor(.memoryMuted)
                }

                Spacer()

                Image(systemName: memory.mood.icon)
                    .foregroundColor(.memoryImportant)
                    .font(.caption)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color.memoryImportant.opacity(0.15))
                            .shadow(color: Color.memoryImportant.opacity(0.25), radius: 6, y: 2)
                    )
            }

            Text(memory.preview)
                .font(.body)
                .foregroundColor(.white)
                .lineLimit(3)

            if let people = memory.people, !people.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(people, id: \.self) { person in
                            HStack {
                                Image(systemName: "person.circle.fill")
                                    .font(.caption)
                                Text(person)
                                    .font(.caption)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.memoryImportant.opacity(0.22))
                                    .shadow(color: Color.black.opacity(0.25), radius: 3, y: 2)
                            )
                            .foregroundColor(.memoryImportant)
                        }
                    }
                }
            }

            if !memory.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(memory.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .foregroundColor(.memoryMuted)
                        }
                    }
                }
            }

            if let location = memory.location, !location.isEmpty {
                HStack {
                    Image(systemName: "location.fill")
                        .font(.caption)
                        .foregroundColor(.memoryMuted)
                    Text(location)
                        .font(.caption)
                        .foregroundColor(.memoryMuted)
                }
            }
        }
        .padding()
        .memoryDepthCard(cornerRadius: 18, emphasized: memory.isImportant)
    }
}
