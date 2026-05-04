//
//  MoreRootView.swift
//  143MemoryLane
//

import SwiftUI

struct MoreRootView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                List {
                    Section {
                        NavigationLink {
                            AppSettingsView()
                        } label: {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                    } header: {
                        Text("App")
                            .foregroundColor(.memoryMuted)
                    }
                    .listRowBackground(Color.memoryImportant.opacity(0.08))

                    Section {
                        NavigationLink {
                            QuotesLibraryView(viewModel: viewModel)
                        } label: {
                            Label("Quotes library", systemImage: "quote.bubble.fill")
                        }

                        NavigationLink {
                            ReminderSettingsView(viewModel: viewModel)
                        } label: {
                            Label("Journal reminder", systemImage: "bell.badge.fill")
                        }
                    } header: {
                        Text("Reflection & habits")
                            .foregroundColor(.memoryMuted)
                    }
                    .listRowBackground(Color.memoryImportant.opacity(0.08))
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.memoryBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
