import Foundation
import CoreTransferable
import UniformTypeIdentifiers

// MARK: - TodoTask Model
struct TodoTask: Identifiable, Codable, Equatable, Transferable {
    let id: UUID
    var title: String
    var status: TaskStatus
    var priority: TaskPriority
    var dueDate: Date?
    var createdAt: Date
    var comments: [Comment]
    var subtasks: [Subtask]
    
    init(id: UUID = UUID(), title: String, status: TaskStatus = .todo, priority: TaskPriority = .medium, dueDate: Date? = nil, createdAt: Date = Date(), comments: [Comment] = [], subtasks: [Subtask] = []) {
        self.id = id
        self.title = title
        self.status = status
        self.priority = priority
        self.dueDate = dueDate
        self.createdAt = createdAt
        self.comments = comments
        self.subtasks = subtasks
    }
    
    var isOverdue: Bool {
        guard let dueDate = dueDate else { return false }
        return dueDate < Date() && status != .done
    }
    
    var isDueSoon: Bool {
        guard let dueDate = dueDate else { return false }
        let hourFromNow = Date().addingTimeInterval(3600)
        return dueDate <= hourFromNow && dueDate > Date() && status != .done
    }
    
    var completedSubtasksCount: Int {
        subtasks.filter { $0.isCompleted }.count
    }
    
    var totalSubtasksCount: Int {
        subtasks.count
    }
    
    // MARK: - Transferable Conformance
    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .todoTask)
    }
}

// MARK: - Comment
struct Comment: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var createdAt: Date
    
    init(id: UUID = UUID(), text: String, createdAt: Date = Date()) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
    }
}

// MARK: - Subtask
struct Subtask: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    
    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

// MARK: - Task Priority
enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var color: String {
        switch self {
        case .low:
            return "green"
        case .medium:
            return "yellow"
        case .high:
            return "red"
        }
    }
    
    var sortOrder: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

// MARK: - Task Status
enum TaskStatus: String, Codable, CaseIterable {
    case todo = "To Do"
    case inProgress = "In Progress"
    case done = "Done"
    
    var color: String {
        switch self {
        case .todo:
            return "blue"
        case .inProgress:
            return "orange"
        case .done:
            return "green"
        }
    }
}

// MARK: - Custom UTType for TodoTask
extension UTType {
    static let todoTask = UTType(exportedAs: "com.kanbanboard.todotask")
}
