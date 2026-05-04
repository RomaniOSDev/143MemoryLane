//
//  MemoryFeedFilter.swift
//  143MemoryLane
//

import Foundation

struct MemoryFeedFilter: Equatable {
    var searchText: String = ""
    var importantOnly: Bool = false
    var favoritesOnly: Bool = false
    var category: MemoryCategory?
    var mood: MemoryMood?
    var dateFrom: Date?
    var dateTo: Date?

    var hasActiveFilters: Bool {
        importantOnly || favoritesOnly || category != nil || mood != nil || dateFrom != nil || dateTo != nil
    }
}
