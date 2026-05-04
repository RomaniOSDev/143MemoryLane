//
//  MemoryDetailView.swift
//  143MemoryLane
//

import SwiftUI

struct MemoryDetailView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    private let memoryId: UUID

    @Environment(\.dismiss) private var dismiss
    @State private var memoryToEdit: Memory?
    @State private var showDeleteConfirmation = false

    init(viewModel: MemoryLaneViewModel, memory: Memory) {
        self.viewModel = viewModel
        memoryId = memory.id
    }

    private var memory: Memory? {
        viewModel.memory(byId: memoryId)
    }

    var body: some View {
        Group {
            if let memory {
                content(for: memory)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "book.closed")
                        .font(.largeTitle)
                        .foregroundColor(.memoryMuted)
                    Text("Not found")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    Text("This memory may have been deleted.")
                        .font(.subheadline)
                        .foregroundColor(.memoryMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Button("Close") { dismiss() }
                        .foregroundColor(.memoryImportant)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(MemoryScreenChrome())
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.memoryBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(item: $memoryToEdit) { memory in
            EditMemoryView(viewModel: viewModel, memory: memory)
        }
        .alert("Delete this memory?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                if let memory {
                    viewModel.deleteMemory(memory)
                }
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }

    @ViewBuilder
    private func content(for memory: Memory) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header(memory)

                if memory.localPhotoFileName != nil {
                    MemoryPhotoStrip(memory: memory, maxHeight: 280, cornerRadius: 14)
                        .padding(.horizontal)
                }

                if let urlString = memory.imageName,
                   let url = URL(string: urlString),
                   let scheme = url.scheme?.lowercased(),
                   scheme == "http" || scheme == "https" {
                    Link(destination: url) {
                        HStack {
                            Image(systemName: "photo.on.rectangle.angled")
                                .foregroundColor(.memoryImportant)
                            Text("Open photo link")
                                .foregroundColor(.memoryImportant)
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.memoryMuted)
                        }
                        .padding()
                        .memoryInsetPanel(cornerRadius: 12)
                    }
                    .padding(.horizontal)
                } else if let raw = memory.imageName, !raw.isEmpty {
                    Text(raw)
                        .font(.caption)
                        .foregroundColor(.memoryMuted)
                        .padding(.horizontal)
                }

                VStack(alignment: .leading) {
                    Text(memory.description)
                        .font(.body)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .memoryDepthCard(cornerRadius: 16, emphasized: false)
                .padding(.horizontal)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    DetailBox(
                        title: "Category",
                        value: memory.category.rawValue,
                        icon: memory.category.icon,
                        color: .memoryImportant
                    )

                    DetailBox(
                        title: "Mood",
                        value: memory.mood.rawValue,
                        icon: memory.mood.icon,
                        color: .memoryImportant
                    )

                    if let location = memory.location, !location.isEmpty {
                        DetailBox(
                            title: "Place",
                            value: location,
                            icon: "location.fill",
                            color: .memoryImportant
                        )
                    }
                }
                .padding(.horizontal)

                if let people = memory.people, !people.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Together with")
                            .memorySectionTitleStyle()

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(people, id: \.self) { person in
                                    HStack {
                                        Image(systemName: "person.circle.fill")
                                            .foregroundColor(.memoryImportant)
                                        Text(person)
                                            .foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(Color.memoryImportant.opacity(0.22))
                                            .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                if !memory.tags.isEmpty {
                    VStack(alignment: .leading) {
                        Text("Tags")
                            .memorySectionTitleStyle()

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(memory.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule()
                                            .fill(Color.memoryImportant.opacity(0.2))
                                            .shadow(color: Color.black.opacity(0.3), radius: 3, y: 2)
                                    )
                                    .foregroundColor(.memoryImportant)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                HStack(spacing: 12) {
                    Button("Edit") {
                        memoryToEdit = memory
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(MemoryGradients.accentCTA)
                    .foregroundColor(.memoryBackground)
                    .fontWeight(.semibold)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.45), radius: 10, x: 0, y: 5)
                    .shadow(color: Color.memoryImportant.opacity(0.35), radius: 6, x: 0, y: 0)

                    Button("Delete") {
                        showDeleteConfirmation = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.memoryImportant.opacity(0.08))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.memoryImportant.opacity(0.9), Color.memoryImportant.opacity(0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .foregroundColor(.memoryImportant)
                    .fontWeight(.semibold)
                    .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
                }
                .padding()
            }
            .padding(.vertical)
        }
    }

    private func header(_ memory: Memory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(memory.category.emoji)
                    .font(.system(size: 50))

                VStack(alignment: .leading) {
                    Text(memory.title)
                        .font(.largeTitle)
                        .bold()
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color.white.opacity(0.88)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 4, x: 0, y: 3)

                    Text(memory.formattedDate)
                        .font(.subheadline)
                        .foregroundColor(.memoryMuted)
                }

                Spacer()

                if memory.isImportant {
                    Image(systemName: "star.fill")
                        .foregroundColor(.memoryImportant)
                        .font(.title2)
                }
                if memory.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.memoryImportant)
                        .font(.title2)
                }
            }
        }
        .padding()
    }
}
