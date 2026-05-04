//
//  QuoteEditorView.swift
//  143MemoryLane
//

import SwiftUI

struct QuoteEditorView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    /// `nil` means create a new quote.
    let quote: MemoryQuote?

    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var author = ""
    @State private var isFavorite = false

    private var isEditing: Bool { quote != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                    Text("Text")
                        .font(.caption)
                        .foregroundColor(.memoryMuted)

                    TextEditor(text: $text)
                        .frame(minHeight: 140)
                        .foregroundColor(.white)
                        .tint(.memoryImportant)
                        .scrollContentBackground(.hidden)
                        .padding(10)
                        .memoryInsetPanel(cornerRadius: 14)

                    Text("Author")
                        .font(.caption)
                        .foregroundColor(.memoryMuted)

                    TextField("Author", text: $author)
                        .foregroundColor(.white)
                        .tint(.memoryImportant)
                        .padding()
                        .memoryInsetPanel(cornerRadius: 14)

                    Toggle("Favorite", isOn: $isFavorite)
                        .tint(.memoryImportant)
                        .foregroundColor(.white)
                    }
                    .padding()
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isEditing ? "Edit quote" : "New quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.memoryMuted)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .foregroundColor(.memoryImportant)
                        .bold()
                }
            }
            .toolbarBackground(Color.memoryBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                if let quote {
                    text = quote.text
                    author = quote.author
                    isFavorite = quote.isFavorite
                }
            }
        }
        .presentationBackground(Color.memoryBackground)
    }

    private func save() {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedAuthor = author.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else {
            dismiss()
            return
        }

        if let quote {
            var updated = quote
            updated.text = trimmedText
            updated.author = trimmedAuthor.isEmpty ? "Unknown" : trimmedAuthor
            updated.isFavorite = isFavorite
            viewModel.updateQuote(updated)
        } else {
            let newQuote = MemoryQuote(
                id: UUID(),
                text: trimmedText,
                author: trimmedAuthor.isEmpty ? "Unknown" : trimmedAuthor,
                isFavorite: isFavorite
            )
            viewModel.addQuote(newQuote)
        }
        dismiss()
    }
}
