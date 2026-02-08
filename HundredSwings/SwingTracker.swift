import SwiftUI

// MARK: - Swing Category Model
struct SwingCategory: Identifiable, Codable {
    let id: UUID
    var name: String
    var icon: String
    var count: Int
    var isCustom: Bool
    
    init(id: UUID = UUID(), name: String, icon: String, count: Int = 0, isCustom: Bool = false) {
        self.id = id
        self.name = name
        self.icon = icon
        self.count = count
        self.isCustom = isCustom
    }
}

// MARK: - Daily Record
struct DailyRecord: Codable {
    let date: Date
    var categories: [SwingCategory]
    var totalSwings: Int
    
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Swing Tracker
class SwingTracker: ObservableObject {
    @Published var categories: [SwingCategory] = []
    @Published var history: [DailyRecord] = []
    
    private let categoriesKey = "swingCategories"
    private let historyKey = "swingHistory"
    private let lastDateKey = "lastActiveDate"
    
    var totalSwings: Int {
        categories.reduce(0) { $0 + $1.count }
    }
    
    var progressPercentage: Double {
        Double(totalSwings) / 100.0
    }
    
    init() {
        loadData()
        checkForNewDay()
    }
    
    // MARK: - Default Categories
    private static var defaultCategories: [SwingCategory] {
        [
            SwingCategory(name: "Full Swings", icon: "🏌️", isCustom: false),
            SwingCategory(name: "Chips", icon: "⛳", isCustom: false),
            SwingCategory(name: "Pitches", icon: "🎯", isCustom: false),
            SwingCategory(name: "Putts", icon: "🕳️", isCustom: false)
        ]
    }
    
    // MARK: - Actions
    func addSwing(to categoryId: UUID) {
        if let index = categories.firstIndex(where: { $0.id == categoryId }) {
            categories[index].count += 1
            saveData()
            hapticFeedback()
        }
    }
    
    func subtractSwing(from categoryId: UUID) {
        if let index = categories.firstIndex(where: { $0.id == categoryId }),
           categories[index].count > 0 {
            categories[index].count -= 1
            saveData()
        }
    }
    
    func addCategory(name: String) {
        let newCategory = SwingCategory(name: name, icon: "🏌️‍♂️", isCustom: true)
        categories.append(newCategory)
        saveData()
    }
    
    func removeCategory(at offsets: IndexSet) {
        // Only remove custom categories
        let customIndices = categories.enumerated()
            .filter { $0.element.isCustom }
            .map { $0.offset }
        
        for offset in offsets {
            if customIndices.contains(offset) {
                categories.remove(at: offset)
            }
        }
        saveData()
    }
    
    func resetDay() {
        // Save current day to history if there are any swings
        if totalSwings > 0 {
            let record = DailyRecord(date: Date(), categories: categories, totalSwings: totalSwings)
            history.insert(record, at: 0)
            
            // Keep only last 30 days
            if history.count > 30 {
                history = Array(history.prefix(30))
            }
        }
        
        // Reset counts but keep categories
        for i in categories.indices {
            categories[i].count = 0
        }
        
        saveData()
    }
    
    // MARK: - New Day Check
    private func checkForNewDay() {
        let lastDate = UserDefaults.standard.object(forKey: lastDateKey) as? Date ?? Date.distantPast
        
        if !Calendar.current.isDateInToday(lastDate) {
            // It's a new day - save yesterday and reset
            if totalSwings > 0 {
                let record = DailyRecord(date: lastDate, categories: categories, totalSwings: totalSwings)
                history.insert(record, at: 0)
                
                // Keep only last 30 days
                if history.count > 30 {
                    history = Array(history.prefix(30))
                }
                
                // Reset counts
                for i in categories.indices {
                    categories[i].count = 0
                }
            }
            
            UserDefaults.standard.set(Date(), forKey: lastDateKey)
            saveData()
        }
    }
    
    // MARK: - Persistence
    private func saveData() {
        if let encoded = try? JSONEncoder().encode(categories) {
            UserDefaults.standard.set(encoded, forKey: categoriesKey)
        }
        if let encoded = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encoded, forKey: historyKey)
        }
        UserDefaults.standard.set(Date(), forKey: lastDateKey)
    }
    
    private func loadData() {
        if let data = UserDefaults.standard.data(forKey: categoriesKey),
           let decoded = try? JSONDecoder().decode([SwingCategory].self, from: data) {
            categories = decoded
        } else {
            categories = Self.defaultCategories
        }
        
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([DailyRecord].self, from: data) {
            history = decoded
        }
    }
    
    // MARK: - Haptic Feedback
    private func hapticFeedback() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
}
