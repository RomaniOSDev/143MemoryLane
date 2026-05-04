//
//  MemoryFeedFilterSheet.swift
//  143MemoryLane
//

import SwiftUI

struct MemoryFeedFilterSheet: View {
    @Binding var filter: MemoryFeedFilter
    @Environment(\.dismiss) private var dismiss

    @State private var draft = MemoryFeedFilter()

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                    Toggle("Important only", isOn: $draft.importantOnly)
                        .tint(.memoryImportant)
                        .foregroundColor(.white)

                    Toggle("Favorites only", isOn: $draft.favoritesOnly)
                        .tint(.memoryImportant)
                        .foregroundColor(.white)

                    Divider().background(Color.memoryMuted.opacity(0.35))

                    filterRow(title: "Category", value: draft.category?.rawValue ?? "Any") {
                        Button("Any") { draft.category = nil }
                        ForEach(MemoryCategory.allCases, id: \.self) { cat in
                            Button("\(cat.emoji) \(cat.rawValue)") { draft.category = cat }
                        }
                    }

                    filterRow(title: "Mood", value: draft.mood?.rawValue ?? "Any") {
                        Button("Any") { draft.mood = nil }
                        ForEach(MemoryMood.allCases, id: \.self) { mood in
                            Button {
                                draft.mood = mood
                            } label: {
                                Label(mood.rawValue, systemImage: mood.icon)
                            }
                        }
                    }

                    Divider().background(Color.memoryMuted.opacity(0.35))

                    Toggle("Filter from date", isOn: Binding(
                        get: { draft.dateFrom != nil },
                        set: { on in
                            if on {
                                draft.dateFrom = draft.dateFrom ?? Calendar.current.date(byAdding: .month, value: -1, to: Date())
                            } else {
                                draft.dateFrom = nil
                            }
                        }
                    ))
                    .tint(.memoryImportant)
                    .foregroundColor(.white)

                    if draft.dateFrom != nil {
                        DatePicker("From", selection: Binding(
                            get: { draft.dateFrom ?? Date() },
                            set: { draft.dateFrom = $0 }
                        ), displayedComponents: [.date])
                        .foregroundColor(.white)
                        .tint(.memoryImportant)
                    }

                    Toggle("Filter to date", isOn: Binding(
                        get: { draft.dateTo != nil },
                        set: { on in
                            if on {
                                draft.dateTo = draft.dateTo ?? Date()
                            } else {
                                draft.dateTo = nil
                            }
                        }
                    ))
                    .tint(.memoryImportant)
                    .foregroundColor(.white)

                    if draft.dateTo != nil {
                        DatePicker("To", selection: Binding(
                            get: { draft.dateTo ?? Date() },
                            set: { draft.dateTo = $0 }
                        ), displayedComponents: [.date])
                        .foregroundColor(.white)
                        .tint(.memoryImportant)
                    }

                    Button("Clear filters") {
                        draft = MemoryFeedFilter(searchText: draft.searchText)
                    }
                    .foregroundColor(.memoryImportant)
                    .padding(.top, 8)
                    }
                    .padding()
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.memoryMuted)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        filter = draft
                        dismiss()
                    }
                    .foregroundColor(.memoryImportant)
                    .bold()
                }
            }
            .toolbarBackground(Color.memoryBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                draft = filter
            }
        }
        .presentationBackground(Color.memoryBackground)
    }

    private func filterRow(title: String, value: String, @ViewBuilder menu: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundColor(.memoryMuted)

            Menu {
                menu()
            } label: {
                HStack {
                    Text(value)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption)
                        .foregroundColor(.memoryImportant)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .memoryInsetPanel(cornerRadius: 12)
            }
        }
    }
}
