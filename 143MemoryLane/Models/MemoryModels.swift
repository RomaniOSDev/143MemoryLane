//
//  MemoryModels.swift
//  143MemoryLane
//

import Foundation

enum MemoryCategory: String, CaseIterable, Codable {
    case family = "Family"
    case friends = "Friends"
    case travel = "Travel"
    case achievement = "Achievements"
    case love = "Love"
    case career = "Career"
    case health = "Health"
    case celebration = "Celebrations"
    case daily = "Daily life"
    case other = "Other"

    var icon: String {
        switch self {
        case .family: return "house.fill"
        case .friends: return "person.2.fill"
        case .travel: return "airplane"
        case .achievement: return "trophy.fill"
        case .love: return "heart.fill"
        case .career: return "briefcase.fill"
        case .health: return "heart.circle.fill"
        case .celebration: return "gift.fill"
        case .daily: return "sun.max.fill"
        case .other: return "star.fill"
        }
    }

    var emoji: String {
        switch self {
        case .family: return "🏠"
        case .friends: return "👥"
        case .travel: return "✈️"
        case .achievement: return "🏆"
        case .love: return "❤️"
        case .career: return "💼"
        case .health: return "💪"
        case .celebration: return "🎉"
        case .daily: return "☀️"
        case .other: return "✨"
        }
    }
}

enum MemoryMood: String, CaseIterable, Codable {
    case happy = "Happy"
    case grateful = "Grateful"
    case excited = "Excited"
    case peaceful = "Peaceful"
    case nostalgic = "Nostalgic"
    case inspired = "Inspired"
    case loved = "Loved"
    case proud = "Proud"

    var icon: String {
        switch self {
        case .happy: return "face.smiling.fill"
        case .grateful: return "hands.sparkles.fill"
        case .excited: return "bolt.fill"
        case .peaceful: return "leaf.fill"
        case .nostalgic: return "clock.fill"
        case .inspired: return "lightbulb.fill"
        case .loved: return "heart.fill"
        case .proud: return "crown.fill"
        }
    }
}

struct Memory: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var title: String
    var description: String
    var category: MemoryCategory
    var mood: MemoryMood
    var tags: [String]
    var people: [String]?
    var location: String?
    var imageName: String?
    /// JPEG file name stored in app container (`MediaStorage`).
    var localPhotoFileName: String?
    var isImportant: Bool
    var isFavorite: Bool
    let createdAt: Date

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }

    var preview: String {
        if description.count > 100 {
            return String(description.prefix(100)) + "..."
        }
        return description
    }
}

struct MemoryQuote: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var author: String
    var isFavorite: Bool
}

struct MemoryYear: Identifiable, Codable, Hashable {
    var year: Int
    var memories: [UUID]

    var id: Int { year }
}

struct MemoryStat {
    var totalMemories: Int
    var importantMemories: Int
    var favoriteMemories: Int
    var topCategories: [(MemoryCategory, Int)]
    var topMoods: [(MemoryMood, Int)]
    var monthlyActivity: [(String, Int)]
    var streakDays: Int
}
