//
//  FloatingReminderWindow.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import SwiftUI
import AppKit
import Combine

class FloatingReminderWindow: NSWindow {
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 450, height: 100),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        self.level = .floating
        self.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false  // We'll use SwiftUI shadow instead
        self.isMovableByWindowBackground = true

        // Position at top center of screen
        if let screen = NSScreen.main {
            let screenRect = screen.visibleFrame
            let windowRect = self.frame
            let x = screenRect.midX - windowRect.width / 2
            let y = screenRect.maxY - windowRect.height - 20
            self.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
}

struct FloatingReminderView: View {
    @EnvironmentObject var taskManager: TaskManager
    @State private var scale: CGFloat = 0.8
    @State private var opacity: Double = 0

    var body: some View {
        if let reminder = taskManager.currentReminder {
            HStack(spacing: 16) {
                // Animated bell icon
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 50, height: 50)

                    Image(systemName: "bell.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .symbolEffect(.bounce, value: reminder)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Reminder")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white.opacity(0.9))

                    Text(reminder)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(2)
                }

                Spacer(minLength: 20)

                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        scale = 0.8
                        opacity = 0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        taskManager.dismissCurrentReminder()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 32, height: 32)

                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                .help("Dismiss reminder")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                ZStack {
                    // Glassmorphic background
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.3, green: 0.5, blue: 1.0),
                                    Color(red: 0.2, green: 0.4, blue: 0.9)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    // Shine effect
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.4), radius: 20, x: 0, y: 8)
            )
            .padding(12)
            .scaleEffect(scale)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}

@MainActor
class FloatingWindowManager: ObservableObject {
    private var window: FloatingReminderWindow?
    private let taskManager: TaskManager

    init(taskManager: TaskManager) {
        self.taskManager = taskManager
    }

    func showFloatingWindow() {
        if window == nil {
            window = FloatingReminderWindow()
            let hostingView = NSHostingView(rootView: FloatingReminderView().environmentObject(taskManager))
            window?.contentView = hostingView
        }
        window?.orderFrontRegardless()
    }

    func hideFloatingWindow() {
        window?.orderOut(nil)
    }

    func updateFloatingWindow(shouldShow: Bool) {
        if shouldShow {
            showFloatingWindow()
        } else {
            hideFloatingWindow()
        }
    }
}
