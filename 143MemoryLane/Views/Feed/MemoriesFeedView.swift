//
//  MemoriesFeedView.swift
//  143MemoryLane
//

import SwiftUI

struct MemoriesFeedView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    @State private var selectedMemory: Memory?
    @State private var showAddMemorySheet = false
    @State private var filter = MemoryFeedFilter()
    @State private var showFilterSheet = false
    @State private var quoteOverride: MemoryQuote?

    private var displayedMemories: [Memory] {
        viewModel.filteredMemories(filter: filter)
    }

    private var displayedQuote: MemoryQuote? {
        quoteOverride ?? viewModel.todayQuote
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                VStack(spacing: 0) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            StatCard(
                                title: "Memories",
                                value: "\(viewModel.totalMemories)",
                                icon: "book.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Important",
                                value: "\(viewModel.importantMemories)",
                                icon: "star.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Favorites",
                                value: "\(viewModel.favoriteMemories)",
                                icon: "heart.fill",
                                color: .memoryImportant
                            )

                            StatCard(
                                title: "Day streak",
                                value: "\(viewModel.streakDays)",
                                icon: "flame.fill",
                                color: .memoryImportant
                            )
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your memory journal")
                            .memoryHeroTitleStyle()

                        Text("Capture moments that matter.")
                            .font(.subheadline)
                            .foregroundColor(.memoryMuted)
                            .shadow(color: Color.black.opacity(0.35), radius: 2, x: 0, y: 1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 12)

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.memoryMuted)
                        TextField("Search memories…", text: $filter.searchText)
                            .foregroundColor(.white)
                            .tint(.memoryImportant)
                            .autocorrectionDisabled()
                        if !filter.searchText.isEmpty {
                            Button {
                                filter.searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.memoryMuted)
                            }
                        }
                        Button {
                            showFilterSheet = true
                        } label: {
                            Image(systemName: filter.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                                .foregroundColor(.memoryImportant)
                                .font(.title3)
                        }
                        .accessibilityLabel("Filters")
                    }
                    .padding(12)
                    .memoryInsetPanel(cornerRadius: 14)
                    .padding(.horizontal)
                    .padding(.top, 10)

                    if let quote = displayedQuote {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "quote.opening")
                                    .foregroundColor(.memoryImportant)
                                Text("Quote of the day")
                                    .font(.caption)
                                    .foregroundColor(.memoryMuted)
                                Spacer()
                                if viewModel.quotes.count > 1 {
                                    Button("Shuffle") {
                                        quoteOverride = viewModel.randomQuote(excludingId: quote.id)
                                    }
                                    .font(.caption)
                                    .foregroundColor(.memoryImportant)
                                    Button("Today") {
                                        quoteOverride = nil
                                    }
                                    .font(.caption)
                                    .foregroundColor(.memoryMuted)
                                }
                            }

                            Text(quote.text)
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .italic()

                            Text("— \(quote.author)")
                                .font(.caption)
                                .foregroundColor(.memoryMuted)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .memoryDepthCard(cornerRadius: 16, emphasized: false)
                        .padding(.horizontal)
                        .padding(.top, 12)
                    }

                    if displayedMemories.isEmpty {
                        Text("Nothing matches your search or filters.")
                            .font(.subheadline)
                            .foregroundColor(.memoryMuted)
                            .multilineTextAlignment(.center)
                            .padding(.top, 24)
                            .padding(.horizontal)
                        Spacer(minLength: 0)
                    } else {
                        List {
                            ForEach(displayedMemories) { memory in
                                MemoryCard(memory: memory)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedMemory = memory
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                        Button(role: .destructive) {
                                            viewModel.deleteMemory(memory)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }

                                        Button {
                                            viewModel.toggleImportant(memory)
                                        } label: {
                                            Label(memory.isImportant ? "Normal" : "Important", systemImage: "star")
                                        }
                                        .tint(.memoryImportant)

                                        Button {
                                            viewModel.toggleFavorite(memory)
                                        } label: {
                                            Label(memory.isFavorite ? "Unfavorite" : "Favorite", systemImage: "heart")
                                        }
                                        .tint(.memoryImportant)
                                    }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                    }

                    Button("Add memory") {
                        showAddMemorySheet = true
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(MemoryGradients.accentCTA)
                    .foregroundColor(.memoryBackground)
                    .fontWeight(.semibold)
                    .cornerRadius(14)
                    .shadow(color: Color.black.opacity(0.45), radius: 12, x: 0, y: 6)
                    .shadow(color: Color.memoryImportant.opacity(0.45), radius: 8, x: 0, y: 0)
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $selectedMemory) { memory in
                NavigationStack {
                    MemoryDetailView(viewModel: viewModel, memory: memory)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close") {
                                    selectedMemory = nil
                                }
                                .foregroundColor(.memoryImportant)
                            }
                        }
                }
                .presentationBackground(Color.memoryBackground)
            }
            .sheet(isPresented: $showAddMemorySheet) {
                AddMemoryView(viewModel: viewModel)
            }
            .sheet(isPresented: $showFilterSheet) {
                MemoryFeedFilterSheet(filter: $filter)
            }
        }
    }
}
