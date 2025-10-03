import SwiftUI

struct YTDView: View {
    @ObservedObject var expenseManager: ExpenseManager
    @State private var showingAddExpense = false
    @State private var isButtonPressed = false
    
    private var ytdExpenses: [Expense] {
        expenseManager.yearToDateExpenses()
    }
    
    private var ytdTotal: Double {
        expenseManager.yearToDateTotal()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with total
            VStack(spacing: 20) {
                Text("Year to Date")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
                    .tracking(0.5)
                
                Text(String(format: "$%.2f", ytdTotal))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(0.5)
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.6), value: ytdTotal)
                
                if ytdExpenses.isEmpty {
                    Text("No expenses this year")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                        .padding(.top, 8)
                        .transition(.opacity)
                }
            }
            .padding(.top, 50)
            .padding(.horizontal, 24)
            
            // Expenses List
            if !ytdExpenses.isEmpty {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(ytdExpenses) { expense in
                            ExpenseCard(expense: expense) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    expenseManager.deleteExpense(expense)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 40)
                    .padding(.bottom, 120)
                }
                .transition(.slide)
            } else {
                Spacer()
            }
        }
        .background(Color.black.ignoresSafeArea())
        .overlay(
            // Enhanced Floating Add Button
            Button(action: {
                // Haptic feedback
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showingAddExpense = true
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .frame(width: 64, height: 64)
                    .background(
                        LinearGradient(
                            colors: [.purple, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(Circle())
                    .shadow(color: .purple.opacity(0.6), radius: 20, x: 0, y: 8)
                    .shadow(color: .blue.opacity(0.4), radius: 15, x: 0, y: 4)
                    .scaleEffect(isButtonPressed ? 0.95 : 1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isButtonPressed)
            }
            .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
                isButtonPressed = pressing
            }, perform: {})
            .padding(.bottom, 50)
            .padding(.trailing, 28),
            alignment: .bottomTrailing
        )
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(expenseManager: expenseManager)
        }
    }
}

#Preview {
    YTDView(expenseManager: ExpenseManager())
        .preferredColorScheme(.dark)
} 