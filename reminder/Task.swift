//
//  Task.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import Foundation

struct ReminderTask: Identifiable, Codable {
    var id = UUID()
    var name: String
    var repeatCount: Int  // How many times to remind
    var intervalMinutes: Int  // Every Y minutes
    var startTime: Date
    var endTime: Date
    var isActive: Bool
    var currentRepeatCount: Int  // Track how many times we've reminded

    init(name: String = "", repeatCount: Int = 5, intervalMinutes: Int = 30, startTime: Date = Date(), endTime: Date = Date().addingTimeInterval(3600 * 8), isActive: Bool = false) {
        self.name = name
        self.repeatCount = repeatCount
        self.intervalMinutes = intervalMinutes
        self.startTime = startTime
        self.endTime = endTime
        self.isActive = isActive
        self.currentRepeatCount = 0
    }

    var isTimeActive: Bool {
        let now = Date()
        let calendar = Calendar.current

        let nowComponents = calendar.dateComponents([.hour, .minute], from: now)
        let startComponents = calendar.dateComponents([.hour, .minute], from: startTime)
        let endComponents = calendar.dateComponents([.hour, .minute], from: endTime)

        guard let nowMinutes = nowComponents.hour.map({ $0 * 60 + (nowComponents.minute ?? 0) }),
              let startMinutes = startComponents.hour.map({ $0 * 60 + (startComponents.minute ?? 0) }),
              let endMinutes = endComponents.hour.map({ $0 * 60 + (endComponents.minute ?? 0) }) else {
            return false
        }

        return nowMinutes >= startMinutes && nowMinutes <= endMinutes
    }

    var shouldRemind: Bool {
        return isActive && isTimeActive && currentRepeatCount < repeatCount
    }
}
