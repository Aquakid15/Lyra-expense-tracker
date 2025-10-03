//
//  Lyra_Widget.swift
//  Lyra Widget
//
//  Created by Dax Crowley on 5/26/25.
//

import WidgetKit
import SwiftUI

// MARK: - Expense Category for Widget
enum ExpenseCategory: String, CaseIterable, Codable {
    case food = "Food & Dining"
    case transportation = "Transportation"
    case shopping = "Shopping"
    case utilities = "Utilities"
    case health = "Health"
    case entertainment = "Entertainment"
    case business = "Business"
    case other = "Other"
}

// MARK: - Expense Model for Widget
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
}

// MARK: - Widget Data Manager
struct WidgetDataManager {
    static func loadExpenses() -> [Expense] {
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
    
    static func getWeeklyTotal() -> Double {
        let expenses = loadExpenses()
        let calendar = Calendar.current
        let now = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        
        return expenses.filter { expense in
            expense.date >= weekStart && expense.date <= now
        }.reduce(0) { $0 + $1.amount }
    }
}

// MARK: - Widget Entry
struct LyraWidgetEntry: TimelineEntry {
    let date: Date
    let weeklyTotal: Double
}

// MARK: - Timeline Provider
struct LyraWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> LyraWidgetEntry {
        LyraWidgetEntry(date: Date(), weeklyTotal: 127.45)
    }

    func getSnapshot(in context: Context, completion: @escaping (LyraWidgetEntry) -> ()) {
        let entry = LyraWidgetEntry(date: Date(), weeklyTotal: WidgetDataManager.getWeeklyTotal())
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<LyraWidgetEntry>) -> ()) {
        var entries: [LyraWidgetEntry] = []
        
        // Update every hour
        let currentDate = Date()
        for hourOffset in 0..<24 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = LyraWidgetEntry(date: entryDate, weeklyTotal: WidgetDataManager.getWeeklyTotal())
            entries.append(entry)
        }
        
        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }
}

// MARK: - Widget View
struct LyraWidgetEntryView: View {
    var entry: LyraWidgetProvider.Entry
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("This Week")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .tracking(0.5)
                Spacer()
            }
            
            Spacer()
            
            VStack(spacing: 4) {
                Text("$\(String(format: "%.2f", entry.weeklyTotal))")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple.opacity(0.9), .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .tracking(0.5)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                // Dark background
                Color.black
                
                // Subtle gradient overlay
                LinearGradient(
                    colors: [
                        .purple.opacity(0.1),
                        .blue.opacity(0.05),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Glowing border effect
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .purple.opacity(0.3),
                                .blue.opacity(0.2),
                                .purple.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .blur(radius: 0.5)
            }
        )
        .containerBackground(for: .widget) {
            Color.black
        }
    }
}

// MARK: - Widget Configuration
struct LyraWidget: Widget {
    let kind: String = "LyraWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LyraWidgetProvider()) { entry in
            LyraWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Lyra Weekly")
        .description("See your weekly spending at a glance")
        .supportedFamilies([.systemSmall])
    }
}

// MARK: - Preview
#Preview(as: .systemSmall) {
    LyraWidget()
} timeline: {
    LyraWidgetEntry(date: .now, weeklyTotal: 0.00)
    LyraWidgetEntry(date: .now, weeklyTotal: 42.50)
    LyraWidgetEntry(date: .now, weeklyTotal: 127.89)
    LyraWidgetEntry(date: .now, weeklyTotal: 1234.56)
}
