//
//  TaskManager.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import Foundation
import SwiftUI
import UserNotifications
import Combine

@MainActor
class TaskManager: ObservableObject {
    @Published var tasks: [ReminderTask] = []
    @Published var currentReminder: String? = nil

    private var timers: [UUID: Timer] = [:]

    init() {
        loadTasks()
        requestNotificationPermission()
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Error requesting notification permission: \(error)")
            }
        }
    }

    func addTask(_ task: ReminderTask) {
        tasks.append(task)
        saveTasks()
    }

    func updateTask(_ task: ReminderTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()

            if task.isActive {
                startTask(task)
            } else {
                stopTask(task.id)
            }
        }
    }

    func deleteTask(_ task: ReminderTask) {
        stopTask(task.id)
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }

    func startTask(_ task: ReminderTask) {
        stopTask(task.id)

        print("Starting task: \(task.name), interval: \(task.intervalMinutes)m, isTimeActive: \(task.isTimeActive)")

        guard task.shouldRemind else {
            print("Task should not start - shouldRemind is false")
            return
        }

        let timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(task.intervalMinutes * 60), repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.handleTimerFire(taskId: task.id)
            }
        }

        RunLoop.main.add(timer, forMode: .common)
        timers[task.id] = timer

        print("Timer scheduled for every \(task.intervalMinutes) minutes")

        // Fire immediately if within time range
        if task.isTimeActive {
            print("Firing immediately")
            handleTimerFire(taskId: task.id)
        }
    }

    func stopTask(_ taskId: UUID) {
        timers[taskId]?.invalidate()
        timers.removeValue(forKey: taskId)
    }

    private func handleTimerFire(taskId: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else {
            print("Task not found: \(taskId)")
            return
        }

        var task = tasks[index]

        guard task.shouldRemind else {
            print("Task should not remind: \(task.name), isActive: \(task.isActive), isTimeActive: \(task.isTimeActive), count: \(task.currentRepeatCount)/\(task.repeatCount)")
            stopTask(taskId)
            return
        }

        print("🔔 Reminder firing for: \(task.name)")

        // Show reminder
        currentReminder = task.name

        // Send notification
        sendNotification(for: task)

        // Update repeat count
        task.currentRepeatCount += 1
        tasks[index] = task
        saveTasks()

        print("Updated count: \(task.currentRepeatCount)/\(task.repeatCount)")

        // Stop if we've reached the repeat count
        if task.currentRepeatCount >= task.repeatCount {
            print("Task completed, deactivating: \(task.name)")
            tasks[index].isActive = false
            stopTask(taskId)
            saveTasks()
        }
    }

    func sendNotification(for task: ReminderTask) {
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = task.name
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    func dismissCurrentReminder() {
        currentReminder = nil
    }

    // MARK: - Persistence

    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "savedTasks")
        }
    }

    private func loadTasks() {
        if let savedData = UserDefaults.standard.data(forKey: "savedTasks"),
           let decoded = try? JSONDecoder().decode([ReminderTask].self, from: savedData) {
            tasks = decoded

            // Restart active tasks
            for task in tasks where task.isActive {
                startTask(task)
            }
        }
    }
}
