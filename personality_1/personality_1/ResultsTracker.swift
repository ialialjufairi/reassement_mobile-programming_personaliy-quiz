//
//  ResultsTracker.swift
//  QuizMaster
//

import Foundation

class ResultsTracker {
    
    static let instance = ResultsTracker()
    
    private let storage = UserDefaults.standard
    private let storageKey = "completedQuizzes"
    
    struct CompletedQuiz: Codable {
        let id: String
        let title: String
        let outcome: String
        let icon: String
        let details: String
        let completedAt: Date
        let duration: TimeInterval
        
        var dateString: String {
            let format = DateFormatter()
            format.dateStyle = .medium
            format.timeStyle = .short
            return format.string(from: completedAt)
        }
        
        var durationString: String {
            let mins = Int(duration) / 60
            let secs = Int(duration) % 60
            return String(format: "%d:%02d", mins, secs)
        }
    }
    
    private init() {}
    
    // MARK: - Save
    func recordCompletion(
        id: String,
        title: String,
        outcome: String,
        icon: String,
        details: String,
        duration: TimeInterval
    ) {
        var records = fetchAll()
        
        let newRecord = CompletedQuiz(
            id: id,
            title: title,
            outcome: outcome,
            icon: icon,
            details: details,
            completedAt: Date(),
            duration: duration
        )
        
        records.append(newRecord)
        
        if let data = try? JSONEncoder().encode(records) {
            storage.set(data, forKey: storageKey)
        }
    }
    
    // MARK: - Fetch
    func fetchAll() -> [CompletedQuiz] {
        guard let data = storage.data(forKey: storageKey),
              let records = try? JSONDecoder().decode([CompletedQuiz].self, from: data) else {
            return []
        }
        return records.sorted { $0.completedAt > $1.completedAt }
    }
    
    // MARK: - Check Completion
    func isCompleted(id: String) -> Bool {
        let records = fetchAll()
        return records.contains { $0.id == id }
    }
    
    // MARK: - Get Latest
    func getLatest(for id: String) -> CompletedQuiz? {
        let records = fetchAll()
        return records.first { $0.id == id }
    }
    
    // MARK: - Delete
    func remove(at index: Int) {
        var records = fetchAll()
        guard index < records.count else { return }
        records.remove(at: index)
        
        if let data = try? JSONEncoder().encode(records) {
            storage.set(data, forKey: storageKey)
        }
    }
    
    // MARK: - Clear
    func clearAll() {
        storage.removeObject(forKey: storageKey)
    }
    
    // MARK: - Stats
    func getStats() -> (total: Int, unique: Int, totalDuration: TimeInterval) {
        let records = fetchAll()
        let unique = Set(records.map { $0.id }).count
        let totalDuration = records.reduce(0) { $0 + $1.duration }
        return (records.count, unique, totalDuration)
    }
}
