// TaskListView.swift
import SwiftUI
import SwiftData

struct TaskListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskItem.createdAt, order: .reverse)
    private var tasks: [TaskItem]

    @State private var showEditor = false
    @State private var showCompleted = false

    var body: some View {
        NavigationStack {
            List {
                Section("Overdue") {
                    ForEach(filteredTasks(filter: .overdue)) { task in
                        TaskRow(task: task)
                    }
                }
                Section("Today") {
                    ForEach(filteredTasks(filter: .today)) { task in
                        TaskRow(task: task)
                    }
                }
                Section("Upcoming") {
                    ForEach(filteredTasks(filter: .upcoming)) { task in
                        TaskRow(task: task)
                    }
                }
                if showCompleted {
                    Section("Completed") {
                        ForEach(filteredTasks(filter: .completed)) { task in
                            TaskRow(task: task)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Plan")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Toggle(isOn: $showCompleted) {
                        Image(systemName: showCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                    }
                    .toggleStyle(.button)
                    .help("Show/Hide Completed")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showEditor = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityLabel("New Task")
                }
            }
            .sheet(isPresented: $showEditor) {
                TaskEditorView()
            }
        }
    }

    private func filteredTasks(filter: Bucket) -> [TaskItem] {
        let now = Date()
        switch filter {
        case .overdue:
            return tasks.filter { !$0.isCompleted && ($0.dueDate ?? .distantFuture) < now }
        case .today:
            return tasks.filter {
                guard !$0.isCompleted, let due = $0.dueDate else { return false }
                return Calendar.current.isDate(due, inSameDayAs: now)
            }
        case .upcoming:
            return tasks.filter {
                guard !$0.isCompleted, let due = $0.dueDate else { return false }
                return due > now && !Calendar.current.isDate(due, inSameDayAs: now)
            }
        case .completed:
            return tasks.filter { $0.isCompleted }
        }
    }

    enum Bucket { case overdue, today, upcoming, completed }
}

private struct TaskRow: View {
    @Environment(\.modelContext) private var context
    @State var task: TaskItem
    @State private var scheduling = false

    var body: some View {
        HStack {
            Button {
                task.isCompleted.toggle()
                if task.isCompleted {
                    NotificationManager.shared.cancelReminder(for: task.id)
                }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
            }.buttonStyle(.borderless)

            VStack(alignment: .leading) {
                Text(task.title).font(.headline)
                HStack(spacing: 8) {
                    if let due = task.dueDate {
                        Label(DateFormatter.short.string(from: due), systemImage: "calendar")
                    }
                    if let remind = task.remindAt {
                        Label(DateFormatter.short.string(from: remind), systemImage: "bell")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
            NavigationLink(value: task) { Image(systemName: "chevron.right") }
                .opacity(0.4)
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                NotificationManager.shared.cancelReminder(for: task.id)
                context.delete(task)
            } label: { Label("Delete", systemImage: "trash") }
        }
        .contextMenu {
            Button {
                scheduling = true
            } label: { Label("Schedule Reminder", systemImage: "bell.badge") }
        }
        .sheet(isPresented: $scheduling) {
            ReminderQuickSheet(task: task)
        }
    }
}

private struct ReminderQuickSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State var task: TaskItem
    @State private var remindAt: Date = Date().addingTimeInterval(3600)

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Remind at", selection: $remindAt, displayedComponents: [.date, .hourAndMinute])
            }
            .navigationTitle("Reminder")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        task.remindAt = remindAt
                        Task {
                            try? await NotificationManager.shared.scheduleReminder(for: task)
                        }
                        try? context.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
