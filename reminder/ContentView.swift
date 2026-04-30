//
//  ContentView.swift
//  reminder
//
//  Created by Trần Đăng Tư on 30/4/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var taskManager = TaskManager()
    @StateObject private var floatingWindowManager: FloatingWindowManager
    @StateObject private var activeTasksWindowManager: ActiveTasksWindowManager

    init() {
        let manager = TaskManager()
        _taskManager = StateObject(wrappedValue: manager)
        _floatingWindowManager = StateObject(wrappedValue: FloatingWindowManager(taskManager: manager))
        _activeTasksWindowManager = StateObject(wrappedValue: ActiveTasksWindowManager(taskManager: manager))
    }

    var body: some View {
        TaskListView()
            .environmentObject(taskManager)
            .environmentObject(activeTasksWindowManager)
            .onChange(of: taskManager.currentReminder) { oldValue, newValue in
                floatingWindowManager.updateFloatingWindow(shouldShow: newValue != nil)
            }
            .onAppear {
                // Show floating window initially if there's a reminder
                if taskManager.currentReminder != nil {
                    floatingWindowManager.showFloatingWindow()
                }
            }
    }
}

#Preview {
    ContentView()
}
