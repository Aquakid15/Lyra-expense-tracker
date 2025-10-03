import SwiftUI

struct ExpenseCard: View {
    let expense: Expense
    let onDelete: () -> Void
    
    private var categoryColor: Color {
        switch expense.category.color {
        case "orange": return .orange
        case "blue": return .blue
        case "purple": return .purple
        case "green": return .green
        case "red": return .red
        case "pink": return .pink
        case "indigo": return .indigo
        default: return .gray
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(expense.formattedAmount)
                        .font(.system(.title2, design: .rounded, weight: .bold))
                        .foregroundColor(.white)
                        .tracking(0.5)
                    
                    Spacer()
                    
                    // Category indicator
                    HStack(spacing: 4) {
                        Text(expense.category.icon)
                            .font(.system(size: 14))
                        
                        Text(expense.category.rawValue)
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundColor(categoryColor.opacity(0.9))
                            .tracking(0.3)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(categoryColor.opacity(0.15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(categoryColor.opacity(0.3), lineWidth: 0.5)
                            )
                    )
                }
                
                HStack {
                    Text(expense.formattedShortDate)
                        .font(.system(.caption, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                    
                    if let merchant = expense.merchant {
                        Text("•")
                            .foregroundColor(.white.opacity(0.4))
                            .font(.system(.caption, weight: .medium))
                        
                        Text(merchant)
                            .font(.system(.caption, design: .rounded, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                            .tracking(0.3)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                }
            }
            
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    .purple.opacity(0.8),
                                    .blue.opacity(0.6),
                                    .purple.opacity(0.4)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                        .blur(radius: 0.5)
                )
                .shadow(
                    color: .purple.opacity(0.3),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
        .scaleEffect(1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: expense.id)
        .transition(.asymmetric(
            insertion: .scale.combined(with: .opacity),
            removal: .scale.combined(with: .opacity)
        ))
    }
}

#Preview {
    VStack(spacing: 12) {
        ExpenseCard(
            expense: Expense(amount: 23.45, date: Date(), category: .food, merchant: "Starbucks"),
            onDelete: {}
        )
        
        ExpenseCard(
            expense: Expense(amount: 45.67, date: Date(), category: .transportation, merchant: "Shell Gas Station"),
            onDelete: {}
        )
        
        ExpenseCard(
            expense: Expense(amount: 127.89, date: Date(), category: .shopping, merchant: "Amazon"),
            onDelete: {}
        )
        
        ExpenseCard(
            expense: Expense(amount: 15.00, date: Date(), category: .other),
            onDelete: {}
        )
    }
    .preferredColorScheme(.dark)
    .padding()
    .background(Color.black)
} 