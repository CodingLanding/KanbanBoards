import SwiftUI

// MARK: - Content View
struct ContentView: View {
    @StateObject private var taskManager = TaskManager()
    @State private var showingAddTask = false
    @State private var editingTask: TodoTask?
    @State private var selectedTaskId: UUID?
    @State private var newTaskTitle = ""
    @State private var selectedStatus: TaskStatus = .todo
    @State private var selectedPriority: TaskPriority = .medium
    @State private var selectedDueDate: Date = Date()
    @State private var hasDueDate = false
    
    // Detect if we're on iPad
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    private var isIPad: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        NavigationView {
            if isIPad {
                // iPad Layout - All columns visible at once
                iPadLayout
            } else {
                // iPhone Layout - Horizontal scroll
                iPhoneLayout
            }
        }
        .navigationViewStyle(.stack) // This forces full screen on iPad!
    }
    
    // MARK: - iPad Layout (All Columns Visible)
    private var iPadLayout: some View {
        HStack(spacing: 20) {
            ForEach(TaskStatus.allCases, id: \.self) { status in
                KanbanColumnView(
                    status: status,
                    tasks: taskManager.tasks(for: status),
                    taskManager: taskManager,
                    editingTask: $editingTask,
                    selectedTask: Binding(
                        get: {
                            if let id = selectedTaskId {
                                return taskManager.tasks.first(where: { $0.id == id })
                            }
                            return nil
                        },
                        set: { newTask in
                            selectedTaskId = newTask?.id
                        }
                    )
                )
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .navigationTitle("Kanban Board")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddTask = true }) {
                    Label("Add Task", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            taskFormView(isEditing: false)
        }
        .sheet(item: $editingTask) { task in
            taskFormView(isEditing: true, task: task)
        }
        .sheet(isPresented: Binding(
            get: { selectedTaskId != nil },
            set: { if !$0 { selectedTaskId = nil } }
        )) {
            if let taskId = selectedTaskId {
                TaskDetailView(taskManager: taskManager, taskId: taskId)
            }
        }
    }
    
    // MARK: - iPhone Layout (Horizontal Scroll)
    private var iPhoneLayout: some View {
        GeometryReader { geometry in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(TaskStatus.allCases, id: \.self) { status in
                        KanbanColumnView(
                            status: status,
                            tasks: taskManager.tasks(for: status),
                            taskManager: taskManager,
                            editingTask: $editingTask,
                            selectedTask: Binding(
                                get: {
                                    if let id = selectedTaskId {
                                        return taskManager.tasks.first(where: { $0.id == id })
                                    }
                                    return nil
                                },
                                set: { newTask in
                                    selectedTaskId = newTask?.id
                                }
                            )
                        )
                        .frame(width: geometry.size.width * 0.85)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Kanban Board")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddTask = true }) {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            taskFormView(isEditing: false)
        }
        .sheet(item: $editingTask) { task in
            taskFormView(isEditing: true, task: task)
        }
        .sheet(isPresented: Binding(
            get: { selectedTaskId != nil },
            set: { if !$0 { selectedTaskId = nil } }
        )) {
            if let taskId = selectedTaskId {
                TaskDetailView(taskManager: taskManager, taskId: taskId)
            }
        }
    }
    
    @ViewBuilder
    private func taskFormView(isEditing: Bool, task: TodoTask? = nil) -> some View {
        NavigationView {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Task title", text: $newTaskTitle)
                    
                    Picker("Status", selection: $selectedStatus) {
                        ForEach(TaskStatus.allCases, id: \.self) { status in
                            Text(status.rawValue).tag(status)
                        }
                    }
                    
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                            HStack {
                                Circle()
                                    .fill(Color(priority.color))
                                    .frame(width: 10, height: 10)
                                Text(priority.rawValue)
                            }
                            .tag(priority)
                        }
                    }
                }
                
                Section(header: Text("Due Date")) {
                    Toggle("Set due date", isOn: $hasDueDate)
                    
                    if hasDueDate {
                        DatePicker("Due date", selection: $selectedDueDate, displayedComponents: [.date, .hourAndMinute])
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        resetForm()
                        if isEditing {
                            editingTask = nil
                        } else {
                            showingAddTask = false
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isEditing ? "Save" : "Add") {
                        if isEditing, let task = task {
                            var updatedTask = task
                            updatedTask.title = newTaskTitle
                            updatedTask.status = selectedStatus
                            updatedTask.priority = selectedPriority
                            updatedTask.dueDate = hasDueDate ? selectedDueDate : nil
                            taskManager.updateTask(updatedTask)
                            editingTask = nil
                        } else {
                            taskManager.addTask(
                                title: newTaskTitle,
                                status: selectedStatus,
                                priority: selectedPriority,
                                dueDate: hasDueDate ? selectedDueDate : nil
                            )
                            showingAddTask = false
                        }
                        resetForm()
                    }
                    .disabled(newTaskTitle.isEmpty)
                }
            }
            .onAppear {
                if let task = task {
                    loadTaskForEditing(task)
                }
            }
        }
    }
    
    private func loadTaskForEditing(_ task: TodoTask) {
        newTaskTitle = task.title
        selectedStatus = task.status
        selectedPriority = task.priority
        if let dueDate = task.dueDate {
            hasDueDate = true
            selectedDueDate = dueDate
        }
    }
    
    private func resetForm() {
        newTaskTitle = ""
        selectedStatus = .todo
        selectedPriority = .medium
        selectedDueDate = Date()
        hasDueDate = false
    }
}

#Preview {
    ContentView()
}
