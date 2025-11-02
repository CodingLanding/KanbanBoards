import SwiftUI

// MARK: - Kanban Column View
struct KanbanColumnView: View {
    let status: TaskStatus
    let tasks: [TodoTask]
    @ObservedObject var taskManager: TaskManager
    @Binding var editingTask: TodoTask?
    @Binding var selectedTask: TodoTask?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Column Header
            HStack {
                Circle()
                    .fill(Color(status.color))
                    .frame(width: 8, height: 8)
                
                Text(status.rawValue)
                    .font(.headline)
                
                Spacer()
                
                Text("\(tasks.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray5))
                    .cornerRadius(10)
            }
            .padding(.horizontal)
            
            // Tasks List
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(tasks) { task in
                        TaskCardView(
                            task: task,
                            onDelete: {
                                taskManager.deleteTask(task)
                            },
                            onEdit: {
                                editingTask = task
                            },
                            onTap: {
                                selectedTask = task
                            }
                        )
                        .draggable(task) {
                            TaskCardView(task: task, onDelete: {
                                // Empty action for preview
                            })
                            .opacity(0.8)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .dropDestination(for: TodoTask.self) { droppedTasks, location in
            for task in droppedTasks {
                taskManager.updateTaskStatus(task, newStatus: status)
            }
            return true
        }
    }
}
