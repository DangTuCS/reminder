//
//  ActiveTasksWindow.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import SwiftUI
import AppKit
import Combine

class ActiveTasksFloatingWindow: NSPanel {
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 280, height: 200),
            styleMask: [.titled, .closable, .nonactivatingPanel, .resizable],
            backing: .buffered,
            defer: false
        )

        self.title = "Active Reminders"
        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isFloatingPanel = true
        self.isMovableByWindowBackground = true
        self.titlebarAppearsTransparent = false
        self.titleVisibility = .visible

        // Position at top right of screen
        if let screen = NSScreen.main {
            let screenRect = screen.visibleFrame
            let x = screenRect.maxX - self.frame.width - 20
            let y = screenRect.maxY - self.frame.height - 20
            self.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
}

struct ActiveTasksView: View {
    @EnvironmentObject var taskManager: TaskManager

    var activeTasks: [ReminderTask] {
        taskManager.tasks.filter { $0.isActive }
    }

    var body: some View {
        VStack(spacing: 0) {
            if activeTasks.isEmpty {
                // Empty state
                VStack(spacing: 12) {
                    Image(systemName: "bell.slash")
                        .font(.system(size: 30))
                        .foregroundColor(.secondary)

                    Text("No Active Reminders")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(activeTasks) { task in
                            ActiveTaskRowView(task: task)
                        }
                    }
                    .padding(12)
                }
            }
        }
        .frame(minWidth: 280, minHeight: 150)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

struct ActiveTaskRowView: View {
    let task: ReminderTask

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)

                Text(task.name)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)

                Spacer()
            }

            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Image(systemName: "repeat")
                        .font(.system(size: 10))
                    Text("\(task.currentRepeatCount)/\(task.repeatCount)")
                        .font(.system(size: 11))
                }

                HStack(spacing: 4) {
                    Image(systemName: "timer")
                        .font(.system(size: 10))
                    Text("\(task.intervalMinutes)m")
                        .font(.system(size: 11))
                }

                Spacer()
            }
            .foregroundColor(.secondary)

            // Mini progress bar
            ProgressView(value: Double(task.currentRepeatCount), total: Double(task.repeatCount))
                .tint(progressColor)
                .scaleEffect(x: 1, y: 0.6, anchor: .center)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(NSColor.controlBackgroundColor))
        )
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
}

@MainActor
class ActiveTasksWindowManager: ObservableObject {
    private var window: ActiveTasksFloatingWindow?
    private let taskManager: TaskManager
    @Published var isVisible: Bool = false

    init(taskManager: TaskManager) {
        self.taskManager = taskManager
    }

    func toggleWindow() {
        if isVisible {
            hideWindow()
        } else {
            showWindow()
        }
    }

    func showWindow() {
        if window == nil {
            window = ActiveTasksFloatingWindow()
            let hostingView = NSHostingView(rootView: ActiveTasksView().environmentObject(taskManager))
            window?.contentView = hostingView
        }
        window?.orderFront(nil)
        isVisible = true
    }

    func hideWindow() {
        window?.orderOut(nil)
        isVisible = false
    }
}
