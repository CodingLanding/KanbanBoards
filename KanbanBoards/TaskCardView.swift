import SwiftUI

// MARK: - Task Card View
struct TaskCardView: View {
    let task: TodoTask
    let onDelete: () -> Void
    let onEdit: (() -> Void)?
    let onTap: (() -> Void)?
    
    init(task: TodoTask, onDelete: @escaping () -> Void, onEdit: (() -> Void)? = nil, onTap: (() -> Void)? = nil) {
        self.task = task
        self.onDelete = onDelete
        self.onEdit = onEdit
        self.onTap = onTap
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                // Priority indicator - BIGGER (was 12, now 18)
                Circle()
                    .fill(priorityColor)
                    .frame(width: 18, height: 18)
                
                Text(task.title)
                    .font(.body)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                
                Spacer()
                
                // Edit button - BIGGER
                if let onEdit = onEdit {
                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .foregroundColor(.blue)
                            .font(.system(size: 20))
                    }
                }
                
                // Delete button - BIGGER
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                        .font(.system(size: 20))
                }
            }
            
            // Subtasks progress - BIGGER ICONS
            if task.totalSubtasksCount > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "checklist")
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                    
                    Text("\(task.completedSubtasksCount)/\(task.totalSubtasksCount)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    ProgressView(value: Double(task.completedSubtasksCount), total: Double(task.totalSubtasksCount))
                        .frame(width: 70)
                }
            }
            
            // Comments indicator - BIGGER ICON
            if !task.comments.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "text.bubble.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.blue)
                    
                    Text("\(task.comments.count)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            // Due date section - BIGGER ICON
            if let dueDate = task.dueDate {
                HStack(spacing: 6) {
                    Image(systemName: dueDateIcon)
                        .font(.system(size: 18))
                        .foregroundColor(dueDateColor)
                    
                    Text(formatDueDate(dueDate))
                        .font(.subheadline)
                        .foregroundColor(dueDateColor)
                }
            }
            
            // Created date
            Text(task.createdAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(cardBackground)
        .cornerRadius(8)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(task.isOverdue ? Color.red : Color.clear, lineWidth: 2)
        )
        .onTapGesture {
            onTap?()
        }
    }
    
    private var priorityColor: Color {
        switch task.priority {
        case .low:
            return .green
        case .medium:
            return .yellow
        case .high:
            return .red
        }
    }
    
    private var cardBackground: Color {
        if task.isOverdue {
            return Color.red.opacity(0.1)
        } else if task.isDueSoon {
            return Color.orange.opacity(0.1)
        } else {
            return Color(.systemBackground)
        }
    }
    
    private var dueDateIcon: String {
        if task.isOverdue {
            return "exclamationmark.triangle.fill"
        } else if task.isDueSoon {
            return "clock.fill"
        } else {
            return "calendar"
        }
    }
    
    private var dueDateColor: Color {
        if task.isOverdue {
            return .red
        } else if task.isDueSoon {
            return .orange
        } else {
            return .secondary
        }
    }
    
    private func formatDueDate(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            return "Today at \(date.formatted(date: .omitted, time: .shortened))"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow at \(date.formatted(date: .omitted, time: .shortened))"
        } else {
            return date.formatted(date: .abbreviated, time: .shortened)
        }
    }
}
