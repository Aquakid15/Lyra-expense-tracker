import SwiftUI

struct ReceiptConfirmationView: View {
    let receiptData: ReceiptData
    @ObservedObject var expenseManager: ExpenseManager
    let onSave: (Expense) -> Void
    let onCancel: () -> Void
    
    @State private var amount: String
    @State private var selectedDate: Date
    @State private var merchant: String
    @State private var selectedCategory: ExpenseCategory
    @State private var includeTax: Bool = true
    @State private var detectedSubtotal: Double?
    @State private var detectedTax: Double?
    @FocusState private var isAmountFocused: Bool
    
    init(receiptData: ReceiptData, expenseManager: ExpenseManager, onSave: @escaping (Expense) -> Void, onCancel: @escaping () -> Void) {
        self.receiptData = receiptData
        self.expenseManager = expenseManager
        self.onSave = onSave
        self.onCancel = onCancel
        
        self._amount = State(initialValue: String(format: "%.2f", receiptData.amount))
        self._selectedDate = State(initialValue: receiptData.date)
        self._merchant = State(initialValue: receiptData.merchant ?? "")
        self._selectedCategory = State(initialValue: receiptData.category)
        
        // Try to detect if we have subtotal and tax info
        if let subtotal = receiptData.subtotal, let tax = receiptData.tax {
            self._detectedSubtotal = State(initialValue: subtotal)
            self._detectedTax = State(initialValue: tax)
            // If the current amount matches subtotal, suggest including tax
            if abs(receiptData.amount - subtotal) < 0.01 {
                self._includeTax = State(initialValue: true)
                self._amount = State(initialValue: String(format: "%.2f", subtotal + tax))
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Spacer()
                
                // Title
                VStack(spacing: 12) {
                    Text("Confirm Details")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(0.5)
                    
                    Text("Review the scanned information")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                }
                
                Spacer()
                
                VStack(spacing: 24) {
                    // Amount Input
                    VStack(spacing: 16) {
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
                    
                    // Merchant Input
                    VStack(spacing: 16) {
                        Text("Merchant")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                            .tracking(0.5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        TextField("Enter merchant name", text: $merchant)
                            .font(.system(.body, design: .rounded, weight: .medium))
                            .foregroundColor(.white)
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
                    
                    // Category Picker
                    VStack(spacing: 16) {
                        Text("Category")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .foregroundColor(.white.opacity(0.6))
                            .tracking(0.5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Menu {
                            ForEach(ExpenseCategory.allCases, id: \.self) { category in
                                Button(action: {
                                    selectedCategory = category
                                }) {
                                    HStack {
                                        Text(category.icon)
                                        Text(category.rawValue)
                                        if selectedCategory == category {
                                            Spacer()
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                                                    HStack {
                            Text(selectedCategory.icon)
                                .font(.system(size: 16))
                            
                            Text(selectedCategory.rawValue)
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.white)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.trailing, 8) // Add padding to prevent touching delete icon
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
                    
                    // Tax Toggle (if we detected subtotal and tax)
                    if let subtotal = detectedSubtotal, let tax = detectedTax {
                        VStack(spacing: 16) {
                            Text("Tax Information")
                                .font(.system(.headline, design: .rounded, weight: .semibold))
                                .foregroundColor(.white.opacity(0.6))
                                .tracking(0.5)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Text("Subtotal:")
                                        .font(.system(.body, design: .rounded, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                    Spacer()
                                    Text("$\(String(format: "%.2f", subtotal))")
                                        .font(.system(.body, design: .rounded, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                
                                HStack {
                                    Text("Tax:")
                                        .font(.system(.body, design: .rounded, weight: .medium))
                                        .foregroundColor(.white.opacity(0.7))
                                    Spacer()
                                    Text("$\(String(format: "%.2f", tax))")
                                        .font(.system(.body, design: .rounded, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.2))
                                
                                HStack {
                                    Toggle("Include Tax", isOn: $includeTax)
                                        .font(.system(.body, design: .rounded, weight: .semibold))
                                        .foregroundColor(.white)
                                        .toggleStyle(SwitchToggleStyle(tint: .purple))
                                        .onChange(of: includeTax) { newValue in
                                            if newValue {
                                                amount = String(format: "%.2f", subtotal + tax)
                                            } else {
                                                amount = String(format: "%.2f", subtotal)
                                            }
                                        }
                                    
                                    Spacer()
                                    
                                    Text("$\(String(format: "%.2f", includeTax ? subtotal + tax : subtotal))")
                                        .font(.system(.headline, design: .rounded, weight: .bold))
                                        .foregroundColor(.purple)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.black.opacity(0.3))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        }
                    }
                    
                    // Date Picker
                    VStack(spacing: 16) {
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
                
                // Action Buttons
                HStack(spacing: 16) {
                    Button(action: onCancel) {
                        Text("Cancel")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .tracking(0.5)
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 32)
                            .padding(.vertical, 18)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.black.opacity(0.3))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                    
                    Button(action: saveExpense) {
                        Text("Save Expense")
                            .font(.system(.headline, design: .rounded, weight: .semibold))
                            .tracking(0.5)
                            .foregroundColor(.black)
                            .padding(.horizontal, 32)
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
                    }
                    .disabled(amount.isEmpty || Double(amount) == nil)
                    .opacity(amount.isEmpty || Double(amount) == nil ? 0.6 : 1.0)
                }
                
                Spacer()
            }
            .padding(.horizontal, 28)
            .background(Color.black.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }
    
    private func saveExpense() {
        guard let amountValue = Double(amount) else { return }
        
        let expense = Expense(
            amount: amountValue,
            date: selectedDate,
            category: selectedCategory,
            merchant: merchant.isEmpty ? nil : merchant
        )
        
        onSave(expense)
    }
}

#Preview {
    ReceiptConfirmationView(
        receiptData: ReceiptData(
            amount: 23.45,
            date: Date(),
            merchant: "Starbucks",
            category: .food,
            subtotal: 21.95,
            tax: 1.50
        ),
        expenseManager: ExpenseManager(),
        onSave: { _ in },
        onCancel: {}
    )
    .preferredColorScheme(.dark)
} 