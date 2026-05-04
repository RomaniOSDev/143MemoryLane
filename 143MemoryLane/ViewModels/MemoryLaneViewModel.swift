//
//  MemoryLaneViewModel.swift
//  143MemoryLane
//

import Combine
import Foundation

@MainActor
final class MemoryLaneViewModel: ObservableObject {
    @Published var memories: [Memory] = []
    @Published var quotes: [MemoryQuote] = []
    @Published var reminderSettings: JournalReminderSettings = .default

    var totalMemories: Int { memories.count }

    var importantMemories: Int {
        memories.filter(\.isImportant).count
    }

    var favoriteMemories: Int {
        memories.filter(\.isFavorite).count
    }

    var streakDays: Int {
        let calendar = Calendar.current
        var streak = 0
        var date = calendar.startOfDay(for: Date())

        while true {
            let hasMemory = memories.contains { calendar.isDate($0.date, inSameDayAs: date) }
            if hasMemory {
                streak += 1
                guard let previous = calendar.date(byAdding: .day, value: -1, to: date) else { break }
                date = previous
            } else {
                break
            }
        }

        return streak
    }

    /// Longest run of distinct calendar days that each have at least one memory (sorted by date).
    var longestStreakDays: Int {
        let calendar = Calendar.current
        let days = Set(memories.map { calendar.startOfDay(for: $0.date) }).sorted()
        guard !days.isEmpty else { return 0 }
        var best = 1
        var run = 1
        for i in 1..<days.count {
            if let nextDay = calendar.date(byAdding: .day, value: 1, to: days[i - 1]),
               calendar.isDate(nextDay, inSameDayAs: days[i]) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
        }
        return best
    }

    var streakMilestones: [StreakMilestone] {
        let longest = longestStreakDays
        return StreakMilestone.thresholds.map { threshold in
            StreakMilestone(days: threshold, title: StreakMilestone.title(for: threshold), unlocked: longest >= threshold)
        }
    }

    var sortedMemories: [Memory] {
        memories.sorted { $0.date > $1.date }
    }

    func filteredMemories(filter: MemoryFeedFilter) -> [Memory] {
        var result = memories
        let q = filter.searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            result = result.filter { memory in
                memory.title.lowercased().contains(q)
                    || memory.description.lowercased().contains(q)
                    || memory.tags.joined(separator: " ").lowercased().contains(q)
                    || (memory.people?.joined(separator: " ").lowercased().contains(q) ?? false)
                    || (memory.location?.lowercased().contains(q) ?? false)
            }
        }
        if filter.importantOnly {
            result = result.filter(\.isImportant)
        }
        if filter.favoritesOnly {
            result = result.filter(\.isFavorite)
        }
        if let category = filter.category {
            result = result.filter { $0.category == category }
        }
        if let mood = filter.mood {
            result = result.filter { $0.mood == mood }
        }
        let calendar = Calendar.current
        if let from = filter.dateFrom {
            let start = calendar.startOfDay(for: from)
            result = result.filter { calendar.startOfDay(for: $0.date) >= start }
        }
        if let to = filter.dateTo {
            let end = calendar.startOfDay(for: to)
            result = result.filter { calendar.startOfDay(for: $0.date) <= end }
        }
        return result.sorted { $0.date > $1.date }
    }

    var years: [MemoryYear] {
        let calendar = Calendar.current
        let yearsSet = Set(memories.map { calendar.component(.year, from: $0.date) })
        return yearsSet.map { year in
            let memoryIds = memories
                .filter { calendar.component(.year, from: $0.date) == year }
                .map(\.id)
            return MemoryYear(year: year, memories: memoryIds)
        }
        .sorted { $0.year > $1.year }
    }

    var todayQuote: MemoryQuote? {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        guard !quotes.isEmpty else { return nil }
        return quotes[dayOfYear % quotes.count]
    }

    func randomQuote(excludingId: UUID? = nil) -> MemoryQuote? {
        let pool = quotes.filter { excludingId == nil || $0.id != excludingId }
        if let pick = pool.randomElement() { return pick }
        return quotes.randomElement()
    }

    struct CategoryStat: Identifiable {
        let category: MemoryCategory
        let name: String
        let emoji: String
        let count: Int

        var id: MemoryCategory { category }
    }

    var categoryStats: [CategoryStat] {
        let grouped = Dictionary(grouping: memories, by: \.category)
        return grouped.map { category, items in
            CategoryStat(category: category, name: category.rawValue, emoji: category.emoji, count: items.count)
        }
        .sorted { $0.count > $1.count }
    }

    struct MoodStat: Identifiable {
        let mood: MemoryMood
        let name: String
        let icon: String
        let count: Int

        var id: MemoryMood { mood }
    }

    var moodStats: [MoodStat] {
        let grouped = Dictionary(grouping: memories, by: \.mood)
        return grouped.map { mood, items in
            MoodStat(mood: mood, name: mood.rawValue, icon: mood.icon, count: items.count)
        }
        .sorted { $0.count > $1.count }
    }

    struct MonthlyActivity: Identifiable {
        let sortDate: Date
        let month: String
        let count: Int

        var id: String { "\(sortDate.timeIntervalSince1970)" }
    }

    var monthlyActivity: [MonthlyActivity] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: memories) { memory in
            let components = calendar.dateComponents([.year, .month], from: memory.date)
            return calendar.date(from: components) ?? memory.date
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM yyyy"

        return grouped.map { date, items in
            MonthlyActivity(sortDate: date, month: formatter.string(from: date), count: items.count)
        }
        .sorted { $0.sortDate < $1.sortDate }
    }

    func hasMemory(on date: Date) -> Bool {
        let calendar = Calendar.current
        return memories.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func memoryCount(on date: Date) -> Int {
        let calendar = Calendar.current
        return memories.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
    }

    func hasImportantMemory(on date: Date) -> Bool {
        let calendar = Calendar.current
        return memories.contains { calendar.isDate($0.date, inSameDayAs: date) && $0.isImportant }
    }

    func memoriesOnDate(_ date: Date) -> [Memory] {
        let calendar = Calendar.current
        return memories
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func memoriesForYear(_ year: Int) -> [Memory] {
        let calendar = Calendar.current
        return memories
            .filter { calendar.component(.year, from: $0.date) == year }
            .sorted { $0.date > $1.date }
    }

    func memory(byId id: UUID) -> Memory? {
        memories.first { $0.id == id }
    }

    func addMemory(_ memory: Memory) {
        memories.append(memory)
        saveToUserDefaults()
    }

    func updateMemory(_ memory: Memory) {
        if let index = memories.firstIndex(where: { $0.id == memory.id }) {
            memories[index] = memory
            saveToUserDefaults()
        }
    }

    func deleteMemory(_ memory: Memory) {
        if let file = memory.localPhotoFileName {
            MediaStorage.deletePhoto(storedFileName: file)
        }
        memories.removeAll { $0.id == memory.id }
        saveToUserDefaults()
    }

    func toggleImportant(_ memory: Memory) {
        if let index = memories.firstIndex(where: { $0.id == memory.id }) {
            memories[index].isImportant.toggle()
            saveToUserDefaults()
        }
    }

    func toggleFavorite(_ memory: Memory) {
        if let index = memories.firstIndex(where: { $0.id == memory.id }) {
            memories[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func addQuote(_ quote: MemoryQuote) {
        quotes.append(quote)
        saveToUserDefaults()
    }

    func updateQuote(_ quote: MemoryQuote) {
        if let index = quotes.firstIndex(where: { $0.id == quote.id }) {
            quotes[index] = quote
            saveToUserDefaults()
        }
    }

    func deleteQuote(_ quote: MemoryQuote) {
        quotes.removeAll { $0.id == quote.id }
        saveToUserDefaults()
    }

    func toggleQuoteFavorite(_ quote: MemoryQuote) {
        if let index = quotes.firstIndex(where: { $0.id == quote.id }) {
            quotes[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func updateReminderSettings(_ settings: JournalReminderSettings) {
        reminderSettings = settings
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: reminderKey)
        }
        JournalReminderScheduler.apply(settings: settings)
    }

    private let memoriesKey = "memorylane_memories"
    private let quotesKey = "memorylane_quotes"
    private let reminderKey = "memorylane_reminder"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(memories) {
            UserDefaults.standard.set(encoded, forKey: memoriesKey)
        }
        if let encoded = try? JSONEncoder().encode(quotes) {
            UserDefaults.standard.set(encoded, forKey: quotesKey)
        }
        if let encoded = try? JSONEncoder().encode(reminderSettings) {
            UserDefaults.standard.set(encoded, forKey: reminderKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: memoriesKey),
           let decoded = try? JSONDecoder().decode([Memory].self, from: data) {
            memories = decoded
        }

        if let data = UserDefaults.standard.data(forKey: quotesKey),
           let decoded = try? JSONDecoder().decode([MemoryQuote].self, from: data) {
            quotes = decoded
        }

        if let data = UserDefaults.standard.data(forKey: reminderKey),
           let decoded = try? JSONDecoder().decode(JournalReminderSettings.self, from: data) {
            reminderSettings = decoded
        }

        JournalReminderScheduler.apply(settings: reminderSettings)

        if memories.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let memory1 = Memory(
            id: UUID(),
            date: Date().addingTimeInterval(-86400 * 30),
            title: "First date",
            description: "An unforgettable evening at a restaurant with a city view. Warm, romantic, and heartfelt.",
            category: .love,
            mood: .happy,
            tags: ["romance", "evening"],
            people: ["Anna"],
            location: "Orbit Restaurant",
            imageName: nil,
            localPhotoFileName: nil,
            isImportant: true,
            isFavorite: true,
            createdAt: Date()
        )

        let memory2 = Memory(
            id: UUID(),
            date: Date().addingTimeInterval(-86400 * 60),
            title: "Promotion at work",
            description: "Finally got the long-awaited promotion. I am now a senior developer.",
            category: .career,
            mood: .proud,
            tags: ["work", "success"],
            people: nil,
            location: nil,
            imageName: nil,
            localPhotoFileName: nil,
            isImportant: true,
            isFavorite: false,
            createdAt: Date()
        )

        let memory3 = Memory(
            id: UUID(),
            date: Date().addingTimeInterval(-86400 * 90),
            title: "Walk in the park",
            description: "A beautiful sunny day. Birdsong, fresh air, and a slow stroll through the trees.",
            category: .daily,
            mood: .peaceful,
            tags: ["nature", "rest"],
            people: nil,
            location: "Central Park",
            imageName: nil,
            localPhotoFileName: nil,
            isImportant: false,
            isFavorite: false,
            createdAt: Date()
        )

        memories = [memory1, memory2, memory3]

        let quote = MemoryQuote(
            id: UUID(),
            text: "Life is the sum of our memories. Make them bright and happy.",
            author: "Unknown",
            isFavorite: true
        )

        let quote2 = MemoryQuote(
            id: UUID(),
            text: "Small moments become the stories we tell for years.",
            author: "Journal note",
            isFavorite: false
        )

        quotes = [quote, quote2]
        saveToUserDefaults()
    }
}
