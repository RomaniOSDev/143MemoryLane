//
//  JournalReminderScheduler.swift
//  143MemoryLane
//

import Foundation
import UserNotifications

enum JournalReminderScheduler {
    static let notificationId = "memorylane.journal.reminder"

    static func requestAuthorizationIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied, .notDetermined:
            do {
                return try await center.requestAuthorization(options: [.alert, .sound])
            } catch {
                return false
            }
        @unknown default:
            return false
        }
    }

    static func apply(settings: JournalReminderSettings) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [notificationId])

        guard settings.isEnabled else { return }

        var components = DateComponents()
        components.weekday = settings.weekday
        components.hour = settings.hour
        components.minute = settings.minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let content = UNMutableNotificationContent()
        content.title = "Time for your memory"
        content.body = "Capture a moment from your week in the journal."
        content.sound = .default

        let request = UNNotificationRequest(identifier: notificationId, content: content, trigger: trigger)
        center.add(request)
    }
}
