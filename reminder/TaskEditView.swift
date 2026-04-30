//
//  TaskEditView.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import SwiftUI

struct TaskEditView: View {
    @Environment(\.dismiss) var dismiss
    let taskManager: TaskManager
    let task: ReminderTask?

    @State private var name: String
    @State private var repeatCount: Int
    @State private var intervalMinutes: Int
    @State private var startTime: Date
    @State private var endTime: Date

    init(taskManager: TaskManager, task: ReminderTask?) {
        self.taskManager = taskManager
        self.task = task

        _name = State(initialValue: task?.name ?? "")
        _repeatCount = State(initialValue: task?.repeatCount ?? 5)
        _intervalMinutes = State(initialValue: task?.intervalMinutes ?? 30)
        _startTime = State(initialValue: task?.startTime ?? Date())
        _endTime = State(initialValue: task?.endTime ?? Date().addingTimeInterval(3600 * 8))
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Icon
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 80, height: 80)

                        Image(systemName: task == nil ? "plus.circle.fill" : "pencil.circle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(.blue.gradient)
                    }
                    .padding(.top, 20)

                    VStack(spacing: 20) {
                        // Task Name Section
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Task Name", systemImage: "text.cursor")
                                .font(.headline)
                                .foregroundColor(.primary)

                            TextField("e.g., Drink Water, Stand Up, Eye Break", text: $name)
                                .textFieldStyle(.roundedBorder)
                                .font(.body)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.controlBackgroundColor))
                        )

                        // Frequency Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Frequency", systemImage: "repeat")
                                .font(.headline)
                                .foregroundColor(.primary)

                            VStack(spacing: 12) {
                                HStack {
                                    Text("Repeat")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Stepper("\(repeatCount) times", value: $repeatCount, in: 1...100)
                                        .labelsHidden()
                                    Text("\(repeatCount)")
                                        .font(.headline)
                                        .monospacedDigit()
                                        .foregroundColor(.blue)
                                    Text("times")
                                        .foregroundColor(.secondary)
                                }

                                Divider()

                                HStack {
                                    Text("Interval")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Stepper("Every \(intervalMinutes) minutes", value: $intervalMinutes, in: 1...120)
                                        .labelsHidden()
                                    Text("\(intervalMinutes)")
                                        .font(.headline)
                                        .monospacedDigit()
                                        .foregroundColor(.blue)
                                    Text("min")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.controlBackgroundColor))
                        )

                        // Time Range Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Active Hours", systemImage: "clock")
                                .font(.headline)
                                .foregroundColor(.primary)

                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "sunrise.fill")
                                        .foregroundColor(.orange)
                                    Text("Start")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    DatePicker("", selection: $startTime, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                }

                                Divider()

                                HStack {
                                    Image(systemName: "sunset.fill")
                                        .foregroundColor(.purple)
                                    Text("End")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    DatePicker("", selection: $endTime, displayedComponents: .hourAndMinute)
                                        .labelsHidden()
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.controlBackgroundColor))
                        )

                        // Summary Section
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Summary", systemImage: "info.circle")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text(summaryText)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.blue.opacity(0.2), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle(task == nil ? "New Reminder" : "Edit Reminder")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTask()
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(name.isEmpty)
                }
            }
        }
        .frame(minWidth: 550, minHeight: 600)
    }

    private var summaryText: String {
        let taskName = name.isEmpty ? "this task" : "\"\(name)\""
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        let start = timeFormatter.string(from: startTime)
        let end = timeFormatter.string(from: endTime)

        return "You'll be reminded about \(taskName) \(repeatCount) times, every \(intervalMinutes) minutes, between \(start) and \(end)."
    }

    private func saveTask() {
        if let existingTask = task {
            var updatedTask = existingTask
            updatedTask.name = name
            updatedTask.repeatCount = repeatCount
            updatedTask.intervalMinutes = intervalMinutes
            updatedTask.startTime = startTime
            updatedTask.endTime = endTime
            taskManager.updateTask(updatedTask)
        } else {
            let newTask = ReminderTask(
                name: name,
                repeatCount: repeatCount,
                intervalMinutes: intervalMinutes,
                startTime: startTime,
                endTime: endTime,
                isActive: false
            )
            taskManager.addTask(newTask)
        }
        dismiss()
    }
}
