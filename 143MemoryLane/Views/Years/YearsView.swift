//
//  YearsView.swift
//  143MemoryLane
//

import SwiftUI

struct YearsView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    @State private var selectedMemory: Memory?
    @State private var showShareSheet = false
    @State private var shareURL: URL?

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    LazyVStack(spacing: 16) {
                        Text("By year")
                            .memoryHeroTitleStyle()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)

                        ForEach(viewModel.years) { year in
                            YearSection(
                                year: year,
                                memories: viewModel.memoriesForYear(year.year),
                                onSelectMemory: { memory in
                                    selectedMemory = memory
                                },
                                onExportYear: { y in
                                    exportPDF(for: y)
                                }
                            )
                        }
                    }
                    .padding(.vertical)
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
            .sheet(isPresented: $showShareSheet, onDismiss: {
                if let u = shareURL {
                    try? FileManager.default.removeItem(at: u)
                }
                shareURL = nil
            }) {
                if let shareURL {
                    ActivityShareSheet(items: [shareURL])
                }
            }
        }
    }

    private func exportPDF(for year: Int) {
        let items = viewModel.memoriesForYear(year)
        guard let data = MemoryPDFExporter.pdfData(for: items, year: year) else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MemoryLane-\(year).pdf")
        do {
            try data.write(to: url, options: .atomic)
            shareURL = url
            showShareSheet = true
        } catch {
            shareURL = nil
        }
    }
}
