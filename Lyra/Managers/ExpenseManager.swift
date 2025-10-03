import Foundation
import SwiftUI

class ExpenseManager: ObservableObject {
    @Published var expenses: [Expense] = []
    
    // App Group container for sharing data with widget
    private let appGroupIdentifier = "group.lyra.expenses"
    
    private var dataURL: URL {
        if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            return containerURL.appendingPathComponent("expenses.json")
        } else {
            // Fallback to documents directory for main app
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            return documentsDirectory.appendingPathComponent("expenses.json")
        }
    }
    
    // MARK: - Merchant Categorization Database
    private let merchantCategories: [String: ExpenseCategory] = [
        // Food & Dining
        "starbucks": .food,
        "mcdonald": .food,
        "burger king": .food,
        "chipotle": .food,
        "subway": .food,
        "dominos": .food,
        "pizza hut": .food,
        "kfc": .food,
        "taco bell": .food,
        "dunkin": .food,
        "panera": .food,
        "olive garden": .food,
        "applebee": .food,
        "chili": .food,
        "restaurant": .food,
        "cafe": .food,
        "diner": .food,
        "bistro": .food,
        "grill": .food,
        "bar": .food,
        
        // Transportation
        "shell": .transportation,
        "chevron": .transportation,
        "exxon": .transportation,
        "bp": .transportation,
        "mobil": .transportation,
        "texaco": .transportation,
        "arco": .transportation,
        "uber": .transportation,
        "lyft": .transportation,
        "taxi": .transportation,
        "metro": .transportation,
        "bart": .transportation,
        "parking": .transportation,
        "gas": .transportation,
        "fuel": .transportation,
        
        // Shopping
        "amazon": .shopping,
        "walmart": .shopping,
        "target": .shopping,
        "costco": .shopping,
        "best buy": .shopping,
        "apple": .shopping,
        "microsoft": .shopping,
        "home depot": .shopping,
        "lowes": .shopping,
        "macy": .shopping,
        "nordstrom": .shopping,
        "tj maxx": .shopping,
        "marshalls": .shopping,
        "ross": .shopping,
        "cvs": .shopping,
        "walgreens": .shopping,
        "rite aid": .shopping,
        
        // Entertainment
        "netflix": .entertainment,
        "spotify": .entertainment,
        "apple music": .entertainment,
        "hulu": .entertainment,
        "disney": .entertainment,
        "hbo": .entertainment,
        "amazon prime": .entertainment,
        "youtube": .entertainment,
        "twitch": .entertainment,
        "steam": .entertainment,
        "xbox": .entertainment,
        "playstation": .entertainment,
        "cinema": .entertainment,
        "theater": .entertainment,
        "movie": .entertainment,
        "amc": .entertainment,
        "regal": .entertainment,
        
        // Utilities
        "pg&e": .utilities,
        "pacific gas": .utilities,
        "edison": .utilities,
        "electric": .utilities,
        "water": .utilities,
        "gas company": .utilities,
        "internet": .utilities,
        "comcast": .utilities,
        "verizon": .utilities,
        "at&t": .utilities,
        "t-mobile": .utilities,
        "sprint": .utilities,
        "phone": .utilities,
        "cable": .utilities,
        
        // Health
        "pharmacy": .health,
        "hospital": .health,
        "clinic": .health,
        "medical": .health,
        "doctor": .health,
        "dentist": .health,
        "kaiser": .health,
        "blue cross": .health,
        "anthem": .health,
        "aetna": .health,
        "cigna": .health,
        "humana": .health,
        
        // Business
        "office": .business,
        "fedex": .business,
        "ups": .business,
        "usps": .business,
        "staples": .business,
        "office depot": .business,
        "business": .business,
        "conference": .business,
        "hotel": .business,
        "airline": .business,
        "flight": .business,
    ]
    
    init() {
        loadExpenses()
    }
    
    // MARK: - Smart Categorization
    
    func categorizeFromMerchant(_ merchantName: String) -> ExpenseCategory {
        let cleanMerchant = merchantName.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Direct match first
        if let category = merchantCategories[cleanMerchant] {
            return category
        }
        
        // Partial match - check if any key is contained in the merchant name
        for (merchantKey, category) in merchantCategories {
            if cleanMerchant.contains(merchantKey) {
                return category
            }
        }
        
        return .other
    }
    
    func addExpense(_ expense: Expense) {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            expenses.append(expense)
        }
        saveExpenses()
    }
    
    func deleteExpense(_ expense: Expense) {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            expenses.removeAll { $0.id == expense.id }
        }
        saveExpenses()
    }
    
    private func saveExpenses() {
        do {
            let data = try JSONEncoder().encode(expenses)
            try data.write(to: dataURL)
        } catch {
            print("Failed to save expenses: \(error)")
        }
    }
    
    private func loadExpenses() {
        do {
            let data = try Data(contentsOf: dataURL)
            expenses = try JSONDecoder().decode([Expense].self, from: data)
        } catch {
            // File doesn't exist yet or couldn't be decoded
            expenses = []
        }
    }
    
    // MARK: - Static methods for widget access
    
    static func loadExpensesForWidget() -> [Expense] {
        let appGroupIdentifier = "group.lyra.expenses"
        let dataURL: URL
        
        if let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupIdentifier) {
            dataURL = containerURL.appendingPathComponent("expenses.json")
        } else {
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            dataURL = documentsDirectory.appendingPathComponent("expenses.json")
        }
        
        do {
            let data = try Data(contentsOf: dataURL)
            return try JSONDecoder().decode([Expense].self, from: data)
        } catch {
            return []
        }
    }
    
    static func weeklyTotalForWidget() -> Double {
        let expenses = loadExpensesForWidget()
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return expenses.filter { expense in
            expense.date >= weekStart && expense.date <= now
        }.reduce(0) { $0 + $1.amount }
    }
    
    // MARK: - Filtering Methods
    
    func weeklyExpenses() -> [Expense] {
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return expenses.filter { expense in
            expense.date >= weekStart && expense.date <= now
        }.sorted { $0.date > $1.date }
    }
    
    func monthlyExpenses() -> [Expense] {
        let calendar = Calendar.current
        let now = Date()
        let monthStart = calendar.dateInterval(of: .month, for: now)?.start ?? now
        
        return expenses.filter { expense in
            expense.date >= monthStart && expense.date <= now
        }.sorted { $0.date > $1.date }
    }
    
    func yearToDateExpenses() -> [Expense] {
        let calendar = Calendar.current
        let now = Date()
        let yearStart = calendar.dateInterval(of: .year, for: now)?.start ?? now
        
        return expenses.filter { expense in
            expense.date >= yearStart && expense.date <= now
        }.sorted { $0.date > $1.date }
    }
    
    // MARK: - Total Calculations
    
    func weeklyTotal() -> Double {
        weeklyExpenses().reduce(0) { $0 + $1.amount }
    }
    
    func monthlyTotal() -> Double {
        monthlyExpenses().reduce(0) { $0 + $1.amount }
    }
    
    func yearToDateTotal() -> Double {
        yearToDateExpenses().reduce(0) { $0 + $1.amount }
    }
    
    // MARK: - Category Analytics
    
    func expensesByCategory(for period: String = "week") -> [ExpenseCategory: Double] {
        let relevantExpenses: [Expense]
        
        switch period {
        case "week":
            relevantExpenses = weeklyExpenses()
        case "month":
            relevantExpenses = monthlyExpenses()
        case "year":
            relevantExpenses = yearToDateExpenses()
        default:
            relevantExpenses = weeklyExpenses()
        }
        
        var categoryTotals: [ExpenseCategory: Double] = [:]
        
        for expense in relevantExpenses {
            categoryTotals[expense.category, default: 0] += expense.amount
        }
        
        return categoryTotals
    }
} 