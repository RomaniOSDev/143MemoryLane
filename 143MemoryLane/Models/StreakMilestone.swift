//
//  StreakMilestone.swift
//  143MemoryLane
//

import Foundation

struct StreakMilestone: Identifiable {
    let days: Int
    let title: String
    let unlocked: Bool

    var id: Int { days }

    static let thresholds = [7, 14, 30, 100]

    static func title(for days: Int) -> String {
        switch days {
        case 7: return "First week of consistency"
        case 14: return "Two-week rhythm"
        case 30: return "Monthly habit"
        case 100: return "Century of days"
        default: return "\(days) days"
        }
    }
}
