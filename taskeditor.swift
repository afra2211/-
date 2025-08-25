// TaskEditorView.swift
import SwiftUI
import SwiftData

struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var title = ""
    @State private var notes = ""
    @State private var dueDateEnabled = false
    @State private var dueDate = Date()
    @State private var remindEnabled = false
    @State private var remindAt = Date().addingTimeInterval(3600)
    @State private var addRecurrence = false
    @State private var frequency: RecurrenceFrequency = .none
    @State private var interval = 1

    var body: some View {
        NavigationStack {
            Form {
                Section("Basics") {
                    TextField("Title", text: $title)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Schedule") {
                    Toggle("Due date", isOn: $dueDateEnabled)
                    if dueDateEnabled {
                        DatePicker("Due", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    }

                    Toggle("Reminder", isOn: $remindEnabled)
                    if remindEnabled {
                        DatePicker("Remind at", selection: $remindAt, displayedComponents: [.date, .hourAndMinute])
                    }
                }

                Section("Recurrence") {
                    Toggle("Repeat", isOn: $addRecurrence)
                    if addRecurrence {
                        Picker("Frequency", selection: $frequency) {
                            ForEach(RecurrenceFrequency.allCases, id: \.self) { f in
                                Text(f.rawValue.capitalized).tag(f)
                            }
                        }
                        Stepper("Interval: \(interval)", value: $interval, in: 1...30)
                    }
                }
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let recur = addRecurrence && frequency != .none ? RecurrenceRule(frequency: frequency, interval: interval) : nil
        let task = TaskItem(
            title: title.trimmingCharacters(in: .whitespaces),
            notes: notes,
            dueDate: dueDateEnabled ? dueDate : nil,
            remindAt: remindEnabled ? remindAt : nil,
            recurrence: recur
        )
        context.insert(task)
        if remindEnabled {
            Task { try? await NotificationManager.shared.scheduleReminder(for: task) }
        }
        dismiss()
    }
}
