//
//  ReminderSettingsView.swift
//  143MemoryLane
//

import SwiftUI

struct ReminderSettingsView: View {
    @ObservedObject var viewModel: MemoryLaneViewModel

    @State private var isEnabled = false
    @State private var weekday = 1
    @State private var reminderTime = Date()
    @State private var permissionNote: String?

    private var calendar: Calendar { Calendar.current }

    var body: some View {
        ZStack {
            MemoryScreenChrome()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("A weekly reminder to jot down a memory. Everything stays on this device.")
                        .font(.subheadline)
                        .foregroundColor(.memoryMuted)

                    Toggle("Weekly reminder", isOn: $isEnabled)
                        .tint(.memoryImportant)
                        .foregroundColor(.white)

                    if let permissionNote {
                        Text(permissionNote)
                            .font(.caption)
                            .foregroundColor(.memoryImportant)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Day of week")
                            .font(.caption)
                            .foregroundColor(.memoryMuted)

                        Picker("Weekday", selection: $weekday) {
                            ForEach(1...7, id: \.self) { w in
                                Text(weekdayName(w)).tag(w)
                            }
                        }
                        .pickerStyle(.wheel)
                        .frame(maxHeight: 140)
                    }

                    DatePicker("Time", selection: $reminderTime, displayedComponents: [.hourAndMinute])
                        .foregroundColor(.white)
                        .tint(.memoryImportant)

                    Button("Save") {
                        Task { await saveTapped() }
                    }
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(MemoryGradients.accentCTA)
                    .foregroundColor(.memoryBackground)
                    .cornerRadius(14)
                    .shadow(color: Color.black.opacity(0.45), radius: 12, x: 0, y: 6)
                    .padding(.top, 12)
                }
                .padding()
                .memoryDepthCard(cornerRadius: 20, emphasized: false)
                .padding(.horizontal, 16)
            }
        }
        .navigationTitle("Reminder")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.memoryBackground, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            let s = viewModel.reminderSettings
            isEnabled = s.isEnabled
            weekday = s.weekday
            reminderTime = Self.makeDate(hour: s.hour, minute: s.minute, calendar: calendar)
            permissionNote = nil
        }
    }

    private func weekdayName(_ weekday: Int) -> String {
        let symbols = calendar.weekdaySymbols
        guard weekday >= 1, weekday <= symbols.count else { return "\(weekday)" }
        return symbols[weekday - 1]
    }

    private static func makeDate(hour: Int, minute: Int, calendar: Calendar) -> Date {
        var c = DateComponents()
        c.hour = hour
        c.minute = minute
        return calendar.date(from: c) ?? Date()
    }

    private func saveTapped() async {
        permissionNote = nil
        if isEnabled {
            let ok = await JournalReminderScheduler.requestAuthorizationIfNeeded()
            if !ok {
                permissionNote = "Notifications are off. You can enable them in Settings, then try again."
                return
            }
        }

        let comps = calendar.dateComponents([.hour, .minute], from: reminderTime)
        let settings = JournalReminderSettings(
            isEnabled: isEnabled,
            weekday: weekday,
            hour: comps.hour ?? 20,
            minute: comps.minute ?? 0
        )
        viewModel.updateReminderSettings(settings)
    }
}
