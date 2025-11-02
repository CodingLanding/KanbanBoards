import Foundation
import SwiftUI
import Combine
import UserNotifications

// MARK: - Task Manager
@MainActor
class TaskManager: ObservableObject {
    @Published var tasks: [TodoTask] = []
    
    private let saveKey = "SavedTasks"
    
    init() {
        loadTasks()
        requestNotificationPermission()
    }
    
    // MARK: - Notification Permission
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            } else if let error = error {
                print("Error requesting notification permission: \(error)")
            }
        }
    }
    
    // MARK: - Task Operations
    func addTask(title: String, status: TaskStatus = .todo, priority: TaskPriority = .medium, dueDate: Date? = nil) {
        let newTask = TodoTask(title: title, status: status, priority: priority, dueDate: dueDate)
        tasks.append(newTask)
        
        if let dueDate = dueDate {
            scheduleNotification(for: newTask, at: dueDate)
        }
        
        saveTasks()
    }
    
    func deleteTask(_ task: TodoTask) {
        cancelNotification(for: task)
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }
    
    func updateTaskStatus(_ task: TodoTask, newStatus: TaskStatus) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].status = newStatus
            
            // Cancel notification if task is done
            if newStatus == .done {
                cancelNotification(for: task)
            }
            
            saveTasks()
        }
    }
    
    func updateTask(_ task: TodoTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            let oldTask = tasks[index]
            tasks[index] = task
            
            // Reschedule notification if due date changed
            if oldTask.dueDate != task.dueDate {
                cancelNotification(for: task)
                if let dueDate = task.dueDate, task.status != .done {
                    scheduleNotification(for: task, at: dueDate)
                }
            }
            
            saveTasks()
        }
    }
    
    func tasks(for status: TaskStatus) -> [TodoTask] {
        tasks
            .filter { $0.status == status }
            .sorted { $0.priority.sortOrder < $1.priority.sortOrder }
    }
    
    // MARK: - Notifications
    private func scheduleNotification(for task: TodoTask, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Task Due: \(task.title)"
        content.body = "Your task is due now!"
        content.sound = .default
        
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: task.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    private func cancelNotification(for task: TodoTask) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [task.id.uuidString])
    }
    
    // MARK: - Persistence
    private func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }
    
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let decoded = try? JSONDecoder().decode([TodoTask].self, from: data) {
            tasks = decoded
            
            // Reschedule notifications for tasks with due dates
            for task in tasks where task.dueDate != nil && task.status != .done {
                if let dueDate = task.dueDate {
                    scheduleNotification(for: task, at: dueDate)
                }
            }
        }
    }
}
