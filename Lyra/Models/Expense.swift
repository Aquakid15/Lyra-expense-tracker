import Foundation

enum ExpenseCategory: String, CaseIterable, Codable {
    case food = "Food & Dining"
    case transportation = "Transportation"
    case shopping = "Shopping"
    case utilities = "Utilities"
    case health = "Health"
    case entertainment = "Entertainment"
    case business = "Business"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .food: return "🍕"
        case .transportation: return "🚗"
        case .shopping: return "🛒"
        case .utilities: return "🏠"
        case .health: return "💊"
        case .entertainment: return "🎬"
        case .business: return "💼"
        case .other: return "❓"
        }
    }
    
    var color: String {
        switch self {
        case .food: return "orange"
        case .transportation: return "blue"
        case .shopping: return "purple"
        case .utilities: return "green"
        case .health: return "red"
        case .entertainment: return "pink"
        case .business: return "indigo"
        case .other: return "gray"
        }
    }
}

struct Expense: Identifiable, Codable, Hashable {
    var id = UUID()
    let amount: Double
    let date: Date
    let dateAdded: Date
    let category: ExpenseCategory
    let merchant: String?
    
    init(amount: Double, date: Date, category: ExpenseCategory = .other, merchant: String? = nil) {
        self.amount = amount
        self.date = date
        self.dateAdded = Date()
        self.category = category
        self.merchant = merchant
    }
    
    // Custom coding keys to handle the id properly
    enum CodingKeys: String, CodingKey {
        case amount, date, dateAdded, category, merchant
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        amount = try container.decode(Double.self, forKey: .amount)
        date = try container.decode(Date.self, forKey: .date)
        dateAdded = try container.decode(Date.self, forKey: .dateAdded)
        category = try container.decodeIfPresent(ExpenseCategory.self, forKey: .category) ?? .other
        merchant = try container.decodeIfPresent(String.self, forKey: .merchant)
        id = UUID()
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(amount, forKey: .amount)
        try container.encode(date, forKey: .date)
        try container.encode(dateAdded, forKey: .dateAdded)
        try container.encode(category, forKey: .category)
        try container.encode(merchant, forKey: .merchant)
        // Don't encode the id as it's regenerated
    }
    
    var formattedAmount: String {
        return String(format: "$%.2f", amount)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    var formattedShortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
} 