//
//  HomeView.swift
//  143MemoryLane
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    @Binding var selectedTab: Int

    @State private var showAddMemory = false
    @State private var quoteShuffle: MemoryQuote?
    @State private var selectedMemoryDetail: Memory?

    private var greetingTitle: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hello"
        }
    }

    private var displayedQuote: MemoryQuote? {
        quoteShuffle ?? viewModel.todayQuote
    }

    private var recentMemories: [Memory] {
        Array(viewModel.sortedMemories.prefix(8))
    }

    private var lastSevenDaysActivity: [(label: String, date: Date, hasMemory: Bool)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "EEE"
        return (0..<7).reversed().map { back in
            let date = cal.date(byAdding: .day, value: -back, to: today) ?? today
            let short = formatter.string(from: date)
            return (short, date, viewModel.hasMemory(on: date))
        }
    }

    private var memoriesToday: Int {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return viewModel.memories.filter { cal.isDate($0.date, inSameDayAs: today) }.count
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        headerSection

                        quickActionsRow

                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ], spacing: 12) {
                            streakWidget
                            todayWidget
                            miniStatWidget(title: "Total", value: "\(viewModel.totalMemories)", icon: "book.fill")
                            miniStatWidget(title: "Important", value: "\(viewModel.importantMemories)", icon: "star.fill")
                            miniStatWidget(title: "Favorites", value: "\(viewModel.favoriteMemories)", icon: "heart.fill")
                            miniStatWidget(title: "Best run", value: "\(viewModel.longestStreakDays)d", icon: "chart.line.uptrend.xyaxis")
                        }

                        weekHeatmapWidget

                        if let quote = displayedQuote {
                            quoteWidget(quote: quote)
                        }

                        if !recentMemories.isEmpty {
                            recentMemoriesSection
                        }

                        reminderStatusWidget
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddMemory) {
                AddMemoryView(viewModel: viewModel)
            }
            .sheet(item: $selectedMemoryDetail) { memory in
                NavigationStack {
                    MemoryDetailView(viewModel: viewModel, memory: memory)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Close") { selectedMemoryDetail = nil }
                                    .foregroundColor(.memoryImportant)
                            }
                        }
                }
                .presentationBackground(Color.memoryBackground)
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(greetingTitle)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.white.opacity(0.88)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(0.5), radius: 6, x: 0, y: 4)

            Text(formattedHomeDate())
                .font(.subheadline)
                .foregroundColor(.memoryMuted)

            Button {
                showAddMemory = true
            } label: {
                HStack {
                    Image(systemName: "square.and.pencil")
                        .font(.title3)
                    Text("Write a memory")
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                }
                .foregroundColor(.memoryBackground)
                .padding(.vertical, 16)
                .padding(.horizontal, 18)
                .background(MemoryGradients.accentCTA)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.5), radius: 16, x: 0, y: 8)
                .shadow(color: Color.memoryImportant.opacity(0.45), radius: 10, x: 0, y: 0)
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    private var quickActionsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                HomeQuickChip(title: "Journal", icon: "book.fill") { selectedTab = 1 }
                HomeQuickChip(title: "Calendar", icon: "calendar") { selectedTab = 2 }
                HomeQuickChip(title: "Years", icon: "clock.arrow.circlepath") { selectedTab = 3 }
                HomeQuickChip(title: "Stats", icon: "chart.bar.fill") { selectedTab = 4 }
                HomeQuickChip(title: "More", icon: "ellipsis.circle") { selectedTab = 5 }
            }
        }
    }

    private var streakWidget: some View {
        HomeWidgetShell(accent: true) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.memoryImportant)
                    Text("Streak")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.memoryMuted)
                }
                Text("\(viewModel.streakDays)")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("days in a row")
                    .font(.caption)
                    .foregroundColor(.memoryMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var todayWidget: some View {
        HomeWidgetShell {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "sun.max.fill")
                        .foregroundColor(.memoryImportant)
                    Text("Today")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.memoryMuted)
                }
                Text("\(memoriesToday)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(memoriesToday == 1 ? "memory logged" : "memories logged")
                    .font(.caption)
                    .foregroundColor(.memoryMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func miniStatWidget(title: String, value: String, icon: String) -> some View {
        HomeWidgetShell {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.memoryImportant)
                Text(value)
                    .font(.title2)
                    .bold()
                    .foregroundColor(.white)
                Text(title)
                    .font(.caption2)
                    .foregroundColor(.memoryMuted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var weekHeatmapWidget: some View {
        HomeWidgetShell {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Last 7 days")
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "calendar")
                        .foregroundColor(.memoryImportant)
                }
                HStack(spacing: 0) {
                    ForEach(Array(lastSevenDaysActivity.enumerated()), id: \.element.date) { _, item in
                        VStack(spacing: 8) {
                            Text(item.label)
                                .font(.caption2)
                                .foregroundColor(.memoryMuted)
                            Circle()
                                .fill(item.hasMemory ? Color.memoryImportant : Color.memoryMuted.opacity(0.35))
                                .frame(width: 10, height: 10)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func quoteWidget(quote: MemoryQuote) -> some View {
        HomeWidgetShell(accent: false) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "quote.opening")
                        .foregroundColor(.memoryImportant)
                    Text("Inspiration")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.memoryMuted)
                    Spacer()
                    if viewModel.quotes.count > 1 {
                        Button("Shuffle") {
                            quoteShuffle = viewModel.randomQuote(excludingId: quote.id)
                        }
                        .font(.caption)
                        .foregroundColor(.memoryImportant)
                    }
                }
                Text(quote.text)
                    .font(.body)
                    .italic()
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
                Text("— \(quote.author)")
                    .font(.caption)
                    .foregroundColor(.memoryMuted)
            }
        }
    }

    private var recentMemoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Button("See all") {
                    selectedTab = 1
                }
                .font(.subheadline)
                .foregroundColor(.memoryImportant)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(recentMemories) { memory in
                        Button {
                            selectedMemoryDetail = memory
                        } label: {
                            HomeRecentMemoryTile(memory: memory)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var reminderStatusWidget: some View {
        HomeWidgetShell {
            HStack(spacing: 14) {
                Image(systemName: viewModel.reminderSettings.isEnabled ? "bell.badge.fill" : "bell.slash")
                    .font(.title2)
                    .foregroundColor(.memoryImportant)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Weekly reminder")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Text(viewModel.reminderSettings.isEnabled ? "On — open More to adjust" : "Off — enable in More")
                        .font(.caption)
                        .foregroundColor(.memoryMuted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.memoryMuted)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                selectedTab = 5
            }
        }
    }

    private func formattedHomeDate() -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: Date())
    }
}

// MARK: - Shell & chips

private struct HomeWidgetShell<Content: View>: View {
    var accent: Bool = false
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .memoryDepthCard(cornerRadius: 20, emphasized: accent)
    }
}

private struct HomeQuickChip: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(.memoryImportant)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.memoryImportant.opacity(0.22),
                                Color.memoryImportant.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 6, x: 0, y: 3)
            )
            .overlay(
                Capsule()
                    .stroke(
                        LinearGradient(
                            colors: [Color.memoryImportant.opacity(0.65), Color.white.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct HomeRecentMemoryTile: View {
    let memory: Memory

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(memory.category.emoji)
                .font(.title3)
            Text(memory.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(memory.isImportant ? .memoryImportant : .white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(memory.formattedDate)
                .font(.caption2)
                .foregroundColor(.memoryMuted)
        }
        .padding(14)
        .frame(width: 148, alignment: .leading)
        .memoryDepthCard(cornerRadius: 16, emphasized: memory.isImportant)
    }
}
