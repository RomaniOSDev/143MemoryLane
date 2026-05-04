//
//  JournalReminderSettings.swift
//  143MemoryLane
//

import Foundation

/// Weekly reminder; `weekday` uses `Calendar.Component.weekday` (1 = Sunday … 7 = Saturday).
struct JournalReminderSettings: Codable, Equatable {
    var isEnabled: Bool
    var weekday: Int
    var hour: Int
    var minute: Int

    static let `default` = JournalReminderSettings(
        isEnabled: false,
        weekday: 1,
        hour: 20,
        minute: 0
    )
}
