// PlannerApp.swift
import SwiftUI
import SwiftData

@main
struct PlannerApp: App {
    var body: some Scene {
        WindowGroup {
            TaskListView()
                .task {
                    do { try await NotificationManager.shared.requestAuthorization() }
                    catch { print("Notification auth error: \(error)") }
                }
        }
        .modelContainer(for: [TaskItem.self, RecurrenceRule.self])
    }
}
