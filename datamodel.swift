// Models.swift
import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String
    var isCompleted: Bool
    var createdAt: Date
    var dueDate: Date?
    var remindAt: Date?
    var tags: [String]
    var recurrence: RecurrenceRule?

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        isCompleted: Bool = false,
        createdAt: Date = .now,
        dueDate: Date? = nil,
        remindAt: Date? = nil,
        tags: [String] = [],
        recurrence: RecurrenceRule? = nil
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.remindAt = remindAt
        self.tags = tags
        self.recurrence = recurrence
    }
}

/// Keep recurrence simple to start; you can expand later.
enum RecurrenceFrequency: String, Codable, CaseIterable {
    case none, daily, weekly, monthly
}

@Model
final class RecurrenceRule {
    var frequencyRaw: String
    var interval: Int

    var frequency: RecurrenceFrequency {
        get { RecurrenceFrequency(rawValue: frequencyRaw) ?? .none }
        set { frequencyRaw = newValue.rawValue }
    }

    init(frequency: RecurrenceFrequency, interval: Int = 1) {
        self.frequencyRaw = frequency.rawValue
        self.interval = interval
    }
}
