//
//  TaskListView.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import SwiftUI

struct TaskListView: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var activeTasksWindowManager: ActiveTasksWindowManager
    @State private var showingAddTask = false
    @State private var editingTask: ReminderTask?

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color(.windowBackgroundColor), Color(.windowBackgroundColor).opacity(0.95)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    if tasks.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(taskManager.tasks) { task in
                                    TaskRowView(task: task, taskManager: taskManager)
                                        .onTapGesture {
                                            editingTask = task
                                        }
                                        .contextMenu {
                                            Button {
                                                previewReminder(task)
                                            } label: {
                                                Label("Preview Reminder", systemImage: "eye")
                                            }

                                            Divider()

                                            Button(role: .destructive) {
                                                deleteTask(task)
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("My Reminders")
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button(action: { activeTasksWindowManager.toggleWindow() }) {
                        Label(activeTasksWindowManager.isVisible ? "Hide Pin" : "Show Pin",
                              systemImage: activeTasksWindowManager.isVisible ? "pin.slash.fill" : "pin.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .buttonStyle(.plain)
                    .help("Toggle pinned active tasks window")
                }

                ToolbarItem(placement: .primaryAction) {
                    Button(action: { showingAddTask = true }) {
                        Label("Add Reminder", systemImage: "plus.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                    }
                    .buttonStyle(.plain)
                }
            }
            .sheet(isPresented: $showingAddTask) {
                TaskEditView(taskManager: taskManager, task: nil)
            }
            .sheet(item: $editingTask) { task in
                TaskEditView(taskManager: taskManager, task: task)
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)

                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.blue.gradient)
            }

            VStack(spacing: 8) {
                Text("No Reminders Yet")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("Create your first reminder to stay on track")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: { showingAddTask = true }) {
                Label("Create Reminder", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.blue.gradient)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }

    private var tasks: [ReminderTask] {
        taskManager.tasks
    }

    private func deleteTasks(at offsets: IndexSet) {
        for index in offsets {
            let task = taskManager.tasks[index]
            taskManager.deleteTask(task)
        }
    }

    private func deleteTask(_ task: ReminderTask) {
        withAnimation {
            taskManager.deleteTask(task)
        }
    }

    private func previewReminder(_ task: ReminderTask) {
        taskManager.currentReminder = task.name
        // Auto-dismiss after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            taskManager.dismissCurrentReminder()
        }
    }
}

struct TaskRowView: View {
    let task: ReminderTask
    let taskManager: TaskManager
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 16) {
            // Status indicator
            Circle()
                .fill(task.isActive ? Color.green : Color.gray.opacity(0.3))
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 8) {
                Text(task.name)
                    .font(.headline)
                    .foregroundColor(.primary)

                // Progress bar
                HStack(spacing: 8) {
                    ProgressView(value: Double(task.currentRepeatCount), total: Double(task.repeatCount))
                        .frame(width: 100)
                        .tint(progressColor)

                    Text("\(task.currentRepeatCount)/\(task.repeatCount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .monospacedDigit()
                }

                HStack(spacing: 16) {
                    Label("\(task.intervalMinutes)m", systemImage: "timer")
                    Label(timeString(task.startTime) + " - " + timeString(task.endTime), systemImage: "clock")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer(minLength: 20)

            HStack(spacing: 12) {
                // Preview button
                Button(action: {
                    previewReminder()
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: "eye")
                            .font(.system(size: 16))
                            .foregroundColor(.blue)

                        Text("Preview")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .help("Preview reminder notification")

                VStack(spacing: 4) {
                    Toggle("", isOn: Binding(
                        get: { task.isActive },
                        set: { newValue in
                            var updatedTask = task
                            updatedTask.isActive = newValue
                            if newValue {
                                updatedTask.currentRepeatCount = 0
                            }
                            taskManager.updateTask(updatedTask)
                        }
                    ))
                    .labelsHidden()
                    .toggleStyle(.switch)

                    Text(task.isActive ? "Active" : "Paused")
                        .font(.caption2)
                        .foregroundColor(task.isActive ? .green : .secondary)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.controlBackgroundColor))
                .shadow(color: .black.opacity(isHovered ? 0.15 : 0.08), radius: isHovered ? 8 : 4, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(task.isActive ? Color.blue.opacity(0.3) : Color.clear, lineWidth: 1)
        )
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
    }

    private var progressColor: Color {
        let progress = Double(task.currentRepeatCount) / Double(task.repeatCount)
        if progress < 0.33 {
            return .blue
        } else if progress < 0.66 {
            return .orange
        } else {
            return .green
        }
    }

    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func previewReminder() {
        taskManager.currentReminder = task.name
        // Auto-dismiss after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            taskManager.dismissCurrentReminder()
        }
    }
}

#Preview {
    TaskListView()
}
