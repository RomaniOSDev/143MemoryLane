//
//  CalendarView.swift
//  143MemoryLane
//

import SwiftUI

struct CalendarView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel
    @State private var displayedMonth: Date = Date()
    @State private var selectedDate: Date?
    @State private var selectedMemory: Memory?

    private let calendar = Calendar.current

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: displayedMonth)
    }

    private var weekdayHeaders: [String] {
        let symbols = calendar.shortWeekdaySymbols
        return (0..<7).map { offset in
            let index = (calendar.firstWeekday - 1 + offset) % 7
            return symbols[index]
        }
    }

    private var daysInMonth: [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let monthFirstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start) else {
            return []
        }

        var days: [Date?] = []
        var date = monthFirstWeek.start

        while date < monthInterval.end {
            if calendar.isDate(date, equalTo: displayedMonth, toGranularity: .month) {
                days.append(date)
            } else {
                days.append(nil)
            }
            date = calendar.date(byAdding: .day, value: 1, to: date) ?? date
        }

        while days.count % 7 != 0 {
            days.append(nil)
        }

        return days
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MemoryScreenChrome()

                ScrollView {
                    VStack(spacing: 20) {
                        Text("Calendar")
                            .memoryHeroTitleStyle()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)

                        VStack {
                            HStack {
                                Button(action: previousMonth) {
                                    Image(systemName: "chevron.left")
                                        .font(.body.weight(.semibold))
                                        .foregroundColor(.memoryImportant)
                                        .frame(width: 44, height: 44)
                                        .memoryInsetPanel(cornerRadius: 12)
                                }

                                Spacer()

                                Text(monthYearString)
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.white, Color.white.opacity(0.85)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 2)

                                Spacer()

                                Button(action: nextMonth) {
                                    Image(systemName: "chevron.right")
                                        .font(.body.weight(.semibold))
                                        .foregroundColor(.memoryImportant)
                                        .frame(width: 44, height: 44)
                                        .memoryInsetPanel(cornerRadius: 12)
                                }
                            }
                            .padding(.horizontal)

                            HStack {
                                ForEach(weekdayHeaders, id: \.self) { day in
                                    Text(day)
                                        .frame(maxWidth: .infinity)
                                        .foregroundColor(.memoryMuted)
                                        .font(.caption)
                                }
                            }

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, day in
                                    if let date = day {
                                        CalendarDayCell(
                                            date: date,
                                            hasMemory: viewModel.hasMemory(on: date),
                                            memoryCount: viewModel.memoryCount(on: date),
                                            isImportant: viewModel.hasImportantMemory(on: date)
                                        )
                                        .onTapGesture {
                                            selectedDate = date
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .stroke(selectionBorder(for: date), lineWidth: 2)
                                        )
                                    } else {
                                        Color.clear
                                            .aspectRatio(1, contentMode: .fit)
                                    }
                                }
                            }
                        }
                        .padding()
                        .memoryDepthCard(cornerRadius: 20, emphasized: false)
                        .padding(.horizontal)

                        if let selectedDate {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(formattedDate(selectedDate))
                                    .memorySectionTitleStyle()
                                    .padding(.horizontal)

                                let dayMemories = viewModel.memoriesOnDate(selectedDate)
                                if dayMemories.isEmpty {
                                    Text("No memories on this day.")
                                        .font(.subheadline)
                                        .foregroundColor(.memoryMuted)
                                        .padding(.horizontal)
                                } else {
                                    ForEach(dayMemories) { memory in
                                        MiniMemoryCard(memory: memory)
                                            .onTapGesture {
                                                selectedMemory = memory
                                            }
                                    }
                                }
                            }
                            .padding(.top, 8)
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
        }
    }

    private func previousMonth() {
        if let d = calendar.date(byAdding: .month, value: -1, to: displayedMonth) {
            displayedMonth = d
        }
    }

    private func nextMonth() {
        if let d = calendar.date(byAdding: .month, value: 1, to: displayedMonth) {
            displayedMonth = d
        }
    }

    private func selectionBorder(for date: Date) -> Color {
        if let selectedDate, calendar.isDate(date, inSameDayAs: selectedDate) {
            return .memoryImportant
        }
        return .clear
    }
}
