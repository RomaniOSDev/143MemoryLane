//
//  AppExternalLink.swift
//  143MemoryLane
//

import Foundation

/// Legal and policy URLs used across the app.
enum AppExternalLink: String {
    case privacyPolicy = "https://www.termsfeed.com/live/b1aa1996-03fe-4ecd-be58-64bfc5f49dd5"
    case termsOfUse = "https://www.termsfeed.com/live/47025eeb-76ea-4dfa-b203-8c1504cef95b"

    var url: URL? {
        URL(string: rawValue)
    }
}
