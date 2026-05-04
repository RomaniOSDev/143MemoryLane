//
//  MemoryEditorView.swift
//  143MemoryLane
//

import PhotosUI
import SwiftUI
import UIKit

struct AddMemoryView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel

    var body: some View {
        MemoryEditorView(viewModel: viewModel, existing: nil)
    }
}

struct EditMemoryView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    let memory: Memory

    var body: some View {
        MemoryEditorView(viewModel: viewModel, existing: memory)
    }
}

private struct MemoryEditorView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    let existing: Memory?

    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var descriptionText: String = ""
    @State private var date: Date = Date()
    @State private var category: MemoryCategory = .daily
    @State private var mood: MemoryMood = .happy
    @State private var location: String = ""
    @State private var imageName: String = ""
    @State private var people: [String] = []
    @State private var tagsString: String = ""
    @State private var isImportant: Bool = false
    @State private var isFavorite: Bool = false

    @State private var photoPickerItem: PhotosPickerItem?
    @State private var pendingPhotoData: Data?
    @State private var removeLocalPhoto: Bool = false

    private var isEditing: Bool { existing != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                    editorPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            TextField("Title", text: $title)
                                .foregroundColor(.white)
                                .tint(.memoryImportant)

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            TextEditor(text: $descriptionText)
                                .frame(minHeight: 120)
                                .foregroundColor(.white)
                                .tint(.memoryImportant)
                                .scrollContentBackground(.hidden)
                                .padding(8)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color.black.opacity(0.35))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                )

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                                .foregroundColor(.white)
                                .tint(.memoryImportant)
                                .datePickerStyle(.compact)
                        }
                    }

                    editorSectionHeader("Reflection prompts")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(ReflectionPrompt.all) { prompt in
                                Button {
                                    descriptionText += prompt.snippet
                                } label: {
                                    Text(prompt.title)
                                        .font(.caption)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.memoryBackground)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.memoryImportant)
                                        .cornerRadius(20)
                                }
                            }
                        }
                    }

                    editorSectionHeader("Photo")
                    editorPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            PhotosPicker(selection: $photoPickerItem, matching: .images, photoLibrary: .shared()) {
                                Label("Choose from library", systemImage: "photo.on.rectangle.angled")
                                    .foregroundColor(.memoryImportant)
                            }
                            .tint(.memoryImportant)
                            .onChange(of: photoPickerItem) { newItem in
                                guard let newItem else { return }
                                Task {
                                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                                        await MainActor.run {
                                            pendingPhotoData = data
                                            removeLocalPhoto = false
                                        }
                                    }
                                }
                            }

                            if let data = pendingPhotoData, let ui = UIImage(data: data) {
                                Image(uiImage: ui)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 160)
                                    .cornerRadius(10)
                            } else if let name = existing?.localPhotoFileName, !removeLocalPhoto,
                                      let ui = MediaStorage.loadUIImage(storedFileName: name) {
                                Image(uiImage: ui)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 160)
                                    .cornerRadius(10)
                            }

                            if pendingPhotoData != nil || (existing?.localPhotoFileName != nil && !removeLocalPhoto) {
                                Button("Remove attached photo", role: .destructive) {
                                    pendingPhotoData = nil
                                    photoPickerItem = nil
                                    removeLocalPhoto = true
                                }
                                .font(.caption)
                            }

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            TextField("Photo link (URL)", text: $imageName)
                                .foregroundColor(.white)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .keyboardType(.URL)
                                .tint(.memoryImportant)
                        }
                    }

                    editorSectionHeader("Details")
                    editorPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Picker("Category", selection: $category) {
                                ForEach(MemoryCategory.allCases, id: \.self) { cat in
                                    HStack {
                                        Text(cat.emoji)
                                        Text(cat.rawValue)
                                    }
                                    .tag(cat)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.memoryImportant)
                            .foregroundColor(.white)

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            Picker("Mood", selection: $mood) {
                                ForEach(MemoryMood.allCases, id: \.self) { m in
                                    Label(m.rawValue, systemImage: m.icon).tag(m)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.memoryImportant)
                            .foregroundColor(.white)

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            TextField("Place", text: $location)
                                .foregroundColor(.white)
                                .tint(.memoryImportant)
                        }
                    }

                    editorSectionHeader("People")
                    editorPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(people.indices, id: \.self) { index in
                                if index > people.startIndex {
                                    Divider().background(Color.memoryMuted.opacity(0.35))
                                }
                                HStack {
                                    TextField("Name", text: $people[index])
                                        .foregroundColor(.white)

                                    Button {
                                        people.remove(at: index)
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundColor(.memoryImportant)
                                    }
                                }
                            }

                            Button {
                                people.append("")
                            } label: {
                                Label("Add person", systemImage: "plus.circle.fill")
                            }
                            .foregroundColor(.memoryImportant)
                        }
                    }

                    editorSectionHeader("Tags")
                    editorPanel {
                        TextField("Tags, comma separated", text: $tagsString)
                            .foregroundColor(.white)
                            .tint(.memoryImportant)
                    }

                    editorPanel {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle("Mark as important", isOn: $isImportant)
                                .tint(.memoryImportant)
                                .foregroundColor(.white)

                            Divider().background(Color.memoryMuted.opacity(0.35))

                            Toggle("Add to favorites", isOn: $isFavorite)
                                .tint(.memoryImportant)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .scrollContentBackground(.hidden)
        }
        .foregroundColor(.white)
        .navigationTitle(isEditing ? "Edit memory" : "New memory")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.memoryImportant)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundColor(.memoryImportant)
                    .bold()
                }
            }
            .onAppear {
                if let existing {
                    title = existing.title
                    descriptionText = existing.description
                    date = existing.date
                    category = existing.category
                    mood = existing.mood
                    location = existing.location ?? ""
                    imageName = existing.imageName ?? ""
                    people = existing.people ?? []
                    tagsString = existing.tags.joined(separator: ", ")
                    isImportant = existing.isImportant
                    isFavorite = existing.isFavorite
                    removeLocalPhoto = false
                    pendingPhotoData = nil
                    photoPickerItem = nil
                }
            }
        }
        .presentationBackground(Color.memoryBackground)
    }

    @ViewBuilder
    private func editorSectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundColor(.memoryMuted)
    }

    @ViewBuilder
    private func editorPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .memoryInsetPanel(cornerRadius: 16)
    }

    private func resolvedLocalPhotoFileName(memoryId: UUID, previous: String?) -> String? {
        if removeLocalPhoto {
            if let previous {
                MediaStorage.deletePhoto(storedFileName: previous)
            }
            return nil
        }
        guard let data = pendingPhotoData,
              let ui = UIImage(data: data),
              let jpeg = ui.jpegData(compressionQuality: 0.88) else {
            return previous
        }
        do {
            let newName = try MediaStorage.savePhoto(data: jpeg, memoryId: memoryId)
            if let previous {
                MediaStorage.deletePhoto(storedFileName: previous)
            }
            return newName
        } catch {
            return previous
        }
    }

    private func save() {
        let trimmedPeople = people.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        let tags: [String] = tagsString
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let loc = location.trimmingCharacters(in: .whitespacesAndNewlines)
        let link = imageName.trimmingCharacters(in: .whitespacesAndNewlines)

        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing {
            var updated = existing
            updated.date = date
            updated.title = trimmedTitle.isEmpty ? "Untitled" : trimmedTitle
            updated.description = descriptionText
            updated.category = category
            updated.mood = mood
            updated.tags = tags
            updated.people = trimmedPeople.isEmpty ? nil : trimmedPeople
            updated.location = loc.isEmpty ? nil : loc
            updated.imageName = link.isEmpty ? nil : link
            updated.isImportant = isImportant
            updated.isFavorite = isFavorite
            updated.localPhotoFileName = resolvedLocalPhotoFileName(memoryId: existing.id, previous: existing.localPhotoFileName)
            viewModel.updateMemory(updated)
        } else {
            let id = UUID()
            let localName = resolvedLocalPhotoFileName(memoryId: id, previous: nil)
            let memory = Memory(
                id: id,
                date: date,
                title: trimmedTitle.isEmpty ? "Untitled" : trimmedTitle,
                description: descriptionText,
                category: category,
                mood: mood,
                tags: tags,
                people: trimmedPeople.isEmpty ? nil : trimmedPeople,
                location: loc.isEmpty ? nil : loc,
                imageName: link.isEmpty ? nil : link,
                localPhotoFileName: localName,
                isImportant: isImportant,
                isFavorite: isFavorite,
                createdAt: Date()
            )
            viewModel.addMemory(memory)
        }
        dismiss()
    }
}
