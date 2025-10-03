import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var expenseManager: ExpenseManager
    
    @State private var showingReceiptScanner = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 40) {
                Spacer()
                
                // Title
                VStack(spacing: 12) {
                    Text("Add Expense")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(0.5)
                    
                    Text("Choose how to add your expense")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                }
                
                Spacer()
                
                VStack(spacing: 24) {
                    // Receipt Scanning Option
                    Button(action: {
                        showingReceiptScanner = true
                    }) {
                        HStack(spacing: 16) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.purple)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Scan Receipt")
                                    .font(.system(.headline, design: .rounded, weight: .semibold))
                                    .foregroundColor(.white)
                                    .tracking(0.5)
                                
                                Text("Auto-extract amount and category")
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(0.3)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.4))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            LinearGradient(
                                                colors: [.purple.opacity(0.6), .blue.opacity(0.4)],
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
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Manual Entry Option
                    NavigationLink(destination: ManualEntryView(expenseManager: expenseManager)) {
                        HStack(spacing: 16) {
                            Image(systemName: "keyboard.fill")
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Manual Entry")
                                    .font(.system(.headline, design: .rounded, weight: .semibold))
                                    .foregroundColor(.white)
                                    .tracking(0.5)
                                
                                Text("Quick typing for fast entry")
                                    .font(.system(.caption, design: .rounded, weight: .medium))
                                    .foregroundColor(.white.opacity(0.6))
                                    .tracking(0.3)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.4))
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.4))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            LinearGradient(
                                                colors: [.blue.opacity(0.6), .purple.opacity(0.4)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                        .blur(radius: 0.5)
                                )
                                .shadow(
                                    color: .blue.opacity(0.3),
                                    radius: 8,
                                    x: 0,
                                    y: 4
                                )
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
                Spacer()
            }
            .padding(.horizontal, 28)
            .background(Color.black.ignoresSafeArea())
            .navigationBarHidden(true)
            .overlay(
                Button("Cancel") {
                    dismiss()
                }
                .font(.system(.body, design: .rounded, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
                .tracking(0.5)
                .padding(.top, 20)
                .padding(.trailing, 28),
                alignment: .topTrailing
            )
        }
        .sheet(isPresented: $showingReceiptScanner) {
            ReceiptScannerView(expenseManager: expenseManager)
        }
    }
}

// MARK: - Manual Entry View
struct ManualEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var expenseManager: ExpenseManager
    
    @State private var amount: String = ""
    @State private var selectedDate = Date()
    @FocusState private var isAmountFocused: Bool
    @State private var isAddButtonPressed = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Title
            VStack(spacing: 12) {
                Text("Manual Entry")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(0.5)
                
                Text("Enter your expense details")
                    .font(.system(.subheadline, design: .rounded, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .tracking(0.5)
            }
            
            Spacer()
            
            VStack(spacing: 24) {
                // Amount Input
                VStack(spacing: 20) {
                    Text("Amount")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    HStack {
                        Text("$")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.purple)
                        
                        TextField("0.00", text: $amount)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .keyboardType(.decimalPad)
                            .focused($isAmountFocused)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black.opacity(0.4))
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(
                                        LinearGradient(
                                            colors: isAmountFocused ? 
                                            [.purple, .blue] : 
                                            [.purple.opacity(0.6), .blue.opacity(0.4)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: isAmountFocused ? 2 : 1.5
                                    )
                                    .blur(radius: 0.5)
                            )
                            .shadow(
                                color: isAmountFocused ? .purple.opacity(0.4) : .clear,
                                radius: 10,
                                x: 0,
                                y: 4
                            )
                    )
                    .animation(.easeInOut(duration: 0.3), value: isAmountFocused)
                }
                
                // Date Picker
                VStack(spacing: 20) {
                    Text("Date")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .accentColor(.purple)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.black.opacity(0.4))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            LinearGradient(
                                                colors: [.purple.opacity(0.6), .blue.opacity(0.4)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                        .blur(radius: 0.5)
                                )
                        )
                }
            }
            
            Spacer()
            
            // Add Button
            Button(action: addExpense) {
                HStack {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                    Text("Add Expense")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                        .tracking(0.5)
                }
                .foregroundColor(.black)
                .padding(.horizontal, 40)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: [.purple, .blue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .purple.opacity(0.4), radius: 15, x: 0, y: 8)
                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 4)
                .scaleEffect(isAddButtonPressed ? 0.95 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isAddButtonPressed)
            }
            .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
                isAddButtonPressed = pressing
            }, perform: {})
            .disabled(amount.isEmpty || Double(amount) == nil)
            .opacity(amount.isEmpty || Double(amount) == nil ? 0.6 : 1.0)
            .animation(.easeInOut(duration: 0.3), value: amount.isEmpty)
            
            Spacer()
        }
        .padding(.horizontal, 28)
        .background(Color.black.ignoresSafeArea())
        .navigationBarHidden(true)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5)) {
                isAmountFocused = true
            }
        }
    }
    
    private func addExpense() {
        guard let amountValue = Double(amount) else { return }
        
        // Haptic feedback
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        
        let expense = Expense(amount: amountValue, date: selectedDate, category: .other)
        
        withAnimation(.easeInOut(duration: 0.3)) {
            expenseManager.addExpense(expense)
        }
        
        dismiss()
    }
}

#Preview {
    AddExpenseView(expenseManager: ExpenseManager())
        .preferredColorScheme(.dark)
} 