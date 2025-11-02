import SwiftUI

// MARK: - Task Detail View
struct TaskDetailView: View {
    @ObservedObject var taskManager: TaskManager
    @Environment(\.dismiss) var dismiss
    let taskId: UUID
    
    @State private var newCommentText = ""
    @State private var newSubtaskTitle = ""
    @State private var showingAddSubtask = false
    
    private var task: TodoTask? {
        taskManager.tasks.first(where: { $0.id == taskId })
    }
    
    var body: some View {
        NavigationView {
            Group {
                if let task = task {
                    List {
                        // Task Info Section
                        Section(header: Text("Task Info")) {
                            HStack {
                                Text("Priority")
                                Spacer()
                                Circle()
                                    .fill(priorityColor(task.priority))
                                    .frame(width: 12, height: 12)
                                Text(task.priority.rawValue)
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack {
                                Text("Status")
                                Spacer()
                                Text(task.status.rawValue)
                                    .foregroundColor(.secondary)
                            }
                            
                            if let dueDate = task.dueDate {
                                HStack {
                                    Text("Due Date")
                                    Spacer()
                                    Text(dueDate.formatted(date: .abbreviated, time: .shortened))
                                        .foregroundColor(task.isOverdue ? .red : .secondary)
                                }
                            }
                            
                            HStack {
                                Text("Created")
                                Spacer()
                                Text(task.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        // Subtasks Section
                        Section(header: HStack {
                            Text("Checklist")
                            Spacer()
                            Button(action: { showingAddSubtask = true }) {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }) {
                            if task.subtasks.isEmpty {
                                Text("No items yet")
                                    .foregroundColor(.secondary)
                                    .italic()
                            } else {
                                ForEach(task.subtasks) { subtask in
                                    HStack {
                                        Button(action: {
                                            toggleSubtask(subtask)
                                        }) {
                                            Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                                .foregroundColor(subtask.isCompleted ? .green : .gray)
                                        }
                                        .buttonStyle(BorderlessButtonStyle())
                                        
                                        Text(subtask.title)
                                            .strikethrough(subtask.isCompleted)
                                            .foregroundColor(subtask.isCompleted ? .secondary : .primary)
                                        
                                        Spacer()
                                    }
                                }
                                .onDelete(perform: deleteSubtasks)
                            }
                        }
                        
                        // Comments Section
                        Section(header: Text("Comments")) {
                            if task.comments.isEmpty {
                                Text("No comments yet")
                                    .foregroundColor(.secondary)
                                    .italic()
                            } else {
                                ForEach(task.comments) { comment in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(comment.text)
                                            .font(.body)
                                        
                                        Text(comment.createdAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .onDelete(perform: deleteComments)
                            }
                            
                            // Add Comment Field
                            HStack {
                                TextField("Add a comment...", text: $newCommentText)
                                
                                Button(action: addComment) {
                                    Image(systemName: "paperplane.fill")
                                        .foregroundColor(.blue)
                                }
                                .disabled(newCommentText.isEmpty)
                            }
                        }
                    }
                    .navigationTitle(task.title)
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                dismiss()
                            }
                        }
                    }
                } else {
                    Text("Task not found")
                }
            }
            .alert("Add Checklist Item", isPresented: $showingAddSubtask) {
                TextField("Item title", text: $newSubtaskTitle)
                Button("Cancel", role: .cancel) {
                    newSubtaskTitle = ""
                }
                Button("Add") {
                    addSubtask()
                }
            }
        }
    }
    
    private func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .low:
            return .green
        case .medium:
            return .yellow
        case .high:
            return .red
        }
    }
    
    private func addComment() {
        guard !newCommentText.isEmpty, var updatedTask = task else { return }
        
        let newComment = Comment(text: newCommentText)
        updatedTask.comments.append(newComment)
        taskManager.updateTask(updatedTask)
        
        newCommentText = ""
    }
    
    private func deleteComments(at offsets: IndexSet) {
        guard var updatedTask = task else { return }
        updatedTask.comments.remove(atOffsets: offsets)
        taskManager.updateTask(updatedTask)
    }
    
    private func addSubtask() {
        guard !newSubtaskTitle.isEmpty, var updatedTask = task else { return }
        
        let newSubtask = Subtask(title: newSubtaskTitle)
        updatedTask.subtasks.append(newSubtask)
        taskManager.updateTask(updatedTask)
        
        newSubtaskTitle = ""
        showingAddSubtask = false
    }
    
    private func toggleSubtask(_ subtask: Subtask) {
        guard var updatedTask = task else { return }
        if let index = updatedTask.subtasks.firstIndex(where: { $0.id == subtask.id }) {
            updatedTask.subtasks[index].isCompleted.toggle()
            taskManager.updateTask(updatedTask)
        }
    }
    
    private func deleteSubtasks(at offsets: IndexSet) {
        guard var updatedTask = task else { return }
        updatedTask.subtasks.remove(atOffsets: offsets)
        taskManager.updateTask(updatedTask)
    }
}
