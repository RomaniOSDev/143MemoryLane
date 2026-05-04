//
//  QuotesLibraryView.swift
//  143MemoryLane
//

import SwiftUI

struct QuotesLibraryView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    @State private var quoteToEdit: MemoryQuote?
    @State private var showAdd = false

    var body: some View {
        ZStack {
            MemoryScreenChrome()

            if viewModel.quotes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 48))
                        .foregroundColor(.memoryMuted)
                    Text("No quotes yet")
                        .font(.title3)
                        .bold()
                        .foregroundColor(.white)
                    Text("Add lines that inspire you.")
                        .font(.subheadline)
                        .foregroundColor(.memoryMuted)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.quotes) { quote in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(quote.text)
                                .font(.body)
                                .foregroundColor(.white)
                            Text("— \(quote.author)")
                                .font(.caption)
                                .foregroundColor(.memoryMuted)
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.memoryImportant.opacity(0.06))
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                viewModel.deleteQuote(quote)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                viewModel.toggleQuoteFavorite(quote)
                            } label: {
                                Label(quote.isFavorite ? "Unfavorite" : "Favorite", systemImage: "heart")
                            }
                            .tint(.memoryImportant)
                        }
                        .onTapGesture {
                            quoteToEdit = quote
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Quotes")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.memoryBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.memoryImportant)
                }
            }
        }
        .sheet(item: $quoteToEdit) { quote in
            QuoteEditorView(viewModel: viewModel, quote: quote)
        }
        .sheet(isPresented: $showAdd) {
            QuoteEditorView(viewModel: viewModel, quote: nil)
        }
    }
}
