import SwiftUI
import Vision
import VisionKit
import AVFoundation
import CoreImage
import CoreImage.CIFilterBuiltins

struct ReceiptScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var expenseManager: ExpenseManager
    @State private var isShowingCamera = false
    @State private var isProcessing = false
    @State private var extractedData: ReceiptData?
    @State private var showingConfirmation = false
    @State private var showingPermissionAlert = false
    @State private var cameraPermissionDenied = false
    @State private var processingStage = ""
    @State private var processingProgress: Double = 0.0
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // Title
                VStack(spacing: 12) {
                    Text("Scan Receipt")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(0.5)
                    
                    Text("Point your camera at the receipt")
                        .font(.system(.subheadline, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                }
                
                Spacer()
                
                // Camera Icon
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.purple.opacity(0.3), .blue.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .overlay(
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [.purple.opacity(0.6), .blue.opacity(0.4)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 2
                                    )
                                    .blur(radius: 0.5)
                            )
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    // Scan Button
                    Button(action: {
                        requestCameraPermission()
                    }) {
                        HStack {
                            Image(systemName: "viewfinder")
                                .font(.system(size: 18, weight: .bold))
                            Text("Start Scanning")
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
                    }
                }
                
                Spacer()
                
                // Manual Entry Option
                Button(action: {
                    dismiss()
                }) {
                    Text("Enter manually instead")
                        .font(.system(.body, design: .rounded, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                        .tracking(0.5)
                }
                
                Spacer()
            }
            .padding(.horizontal, 28)
            
            // Cancel Button
            VStack {
                HStack {
                    Spacer()
                    Button("Cancel") {
                        dismiss()
                    }
                    .font(.system(.body, design: .rounded, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
                    .tracking(0.5)
                    .padding(.top, 20)
                    .padding(.trailing, 28)
                }
                Spacer()
            }
            
            // Enhanced Processing Overlay
            if isProcessing {
                ZStack {
                    Color.black.opacity(0.9)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 24) {
                        // Progress Circle
                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 8)
                                .frame(width: 120, height: 120)
                            
                            Circle()
                                .trim(from: 0, to: processingProgress)
                                .stroke(
                                    LinearGradient(
                                        colors: [.purple, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                )
                                .frame(width: 120, height: 120)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.5), value: processingProgress)
                            
                            Text("\(Int(processingProgress * 100))%")
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 8) {
                            Text("Analyzing Receipt")
                                .font(.system(.title2, design: .rounded, weight: .bold))
                                .foregroundColor(.white)
                                .tracking(0.5)
                            
                            Text(processingStage)
                                .font(.system(.body, design: .rounded, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                                .tracking(0.3)
                                .multilineTextAlignment(.center)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingCamera) {
            CameraView { image in
                processReceiptImageIntelligently(image)
            }
        }
        .sheet(isPresented: $showingConfirmation) {
            if let data = extractedData {
                ReceiptConfirmationView(
                    receiptData: data,
                    expenseManager: expenseManager,
                    onSave: { expense in
                        expenseManager.addExpense(expense)
                        dismiss()
                    },
                    onCancel: {
                        extractedData = nil
                        showingConfirmation = false
                    }
                )
            }
        }
        .alert("Camera Access Required", isPresented: $showingPermissionAlert) {
            if cameraPermissionDenied {
                Button("Settings") {
                    if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsUrl)
                    }
                }
            }
            Button("Use Manual Entry") {
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(cameraPermissionDenied ? 
                "Please enable camera access in Settings to scan receipts." : 
                "Camera is not available on this device. Please use manual entry instead.")
        }
    }
    
    private func requestCameraPermission() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showingPermissionAlert = true
            return
        }
        
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isShowingCamera = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted {
                        self.isShowingCamera = true
                    } else {
                        self.cameraPermissionDenied = true
                        self.showingPermissionAlert = true
                    }
                }
            }
        case .denied, .restricted:
            cameraPermissionDenied = true
            showingPermissionAlert = true
        @unknown default:
            cameraPermissionDenied = true
            showingPermissionAlert = true
        }
    }
    
    // MARK: - Intelligent Receipt Processing Pipeline
    
    private func processReceiptImageIntelligently(_ image: UIImage) {
        isProcessing = true
        processingProgress = 0.0
        
        Task {
            await performIntelligentAnalysis(image)
        }
    }
    
    private func performIntelligentAnalysis(_ image: UIImage) async {
        // Stage 1: Image Preprocessing
        await updateProgress(0.1, "Enhancing image quality...")
        guard let enhancedImage = await enhanceImageForOCR(image) else {
            await finishWithError()
            return
        }
        
        // Stage 2: OCR with Spatial Data
        await updateProgress(0.3, "Extracting text and coordinates...")
        guard let spatialTextData = await extractSpatialTextData(enhancedImage) else {
            await finishWithError()
            return
        }
        
        // Stage 3: Receipt Zone Analysis
        await updateProgress(0.5, "Analyzing receipt structure...")
        let receiptZones = await analyzeReceiptZones(spatialTextData)
        
        // Stage 4: Intelligent Field Extraction
        await updateProgress(0.7, "Identifying key information...")
        let extractedFields = await extractReceiptFields(from: receiptZones)
        
        // Stage 5: Confidence Scoring
        await updateProgress(0.9, "Validating results...")
        let finalData = await validateAndScore(extractedFields)
        
        // Stage 6: Complete
        await updateProgress(1.0, "Analysis complete!")
        
        await MainActor.run {
            if let data = finalData {
                self.extractedData = data
                self.showingConfirmation = true
            } else {
                self.fallbackToManualEntry()
            }
            self.isProcessing = false
        }
    }
    
    @MainActor
    private func updateProgress(_ progress: Double, _ stage: String) {
        processingProgress = progress
        processingStage = stage
    }
    
    @MainActor
    private func finishWithError() {
        isProcessing = false
        fallbackToManualEntry()
    }
    
    @MainActor
    private func fallbackToManualEntry() {
        print("Intelligent OCR failed, falling back to manual entry")
        dismiss()
    }
    
    // MARK: - Advanced Image Enhancement
    
    private func enhanceImageForOCR(_ image: UIImage) async -> UIImage? {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                guard let ciImage = CIImage(image: image) else {
                    continuation.resume(returning: image)
                    return
                }
                
                let context = CIContext()
                var enhancedImage = ciImage
                
                // 1. Perspective correction (deskew)
                enhancedImage = self.correctPerspective(enhancedImage) ?? enhancedImage
                
                // 2. Noise reduction
                let noiseReduction = CIFilter.noiseReduction()
                noiseReduction.inputImage = enhancedImage
                noiseReduction.noiseLevel = 0.02
                noiseReduction.sharpness = 0.4
                if let output = noiseReduction.outputImage {
                    enhancedImage = output
                }
                
                // 3. Adaptive contrast enhancement
                let exposure = CIFilter.exposureAdjust()
                exposure.inputImage = enhancedImage
                exposure.ev = 0.3
                if let output = exposure.outputImage {
                    enhancedImage = output
                }
                
                // 4. Sharpen for text clarity
                let sharpen = CIFilter.sharpenLuminance()
                sharpen.inputImage = enhancedImage
                sharpen.sharpness = 1.0
                if let output = sharpen.outputImage {
                    enhancedImage = output
                }
                
                // 5. Convert to high-contrast grayscale
                let grayscale = CIFilter.colorMonochrome()
                grayscale.inputImage = enhancedImage
                grayscale.color = CIColor.white
                grayscale.intensity = 1.0
                if let output = grayscale.outputImage {
                    enhancedImage = output
                }
                
                // 6. Final contrast boost
                let contrast = CIFilter.colorControls()
                contrast.inputImage = enhancedImage
                contrast.contrast = 1.4
                contrast.brightness = 0.1
                if let output = contrast.outputImage {
                    enhancedImage = output
                }
                
                guard let finalCGImage = context.createCGImage(enhancedImage, from: enhancedImage.extent) else {
                    continuation.resume(returning: image)
                    return
                }
                
                continuation.resume(returning: UIImage(cgImage: finalCGImage))
            }
        }
    }
    
    private func correctPerspective(_ image: CIImage) -> CIImage? {
        // Basic perspective correction - in a full implementation,
        // you'd use rectangle detection to find receipt corners
        let transform = CGAffineTransform.identity
        return image.transformed(by: transform)
    }
    
    // MARK: - Spatial Text Extraction
    
    private func extractSpatialTextData(_ image: UIImage) async -> [SpatialTextElement]? {
        return await withCheckedContinuation { continuation in
            guard let cgImage = image.cgImage else {
                continuation.resume(returning: nil)
                return
            }
            
            let requestHandler = VNImageRequestHandler(cgImage: cgImage)
            let request = VNRecognizeTextRequest { request, error in
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: nil)
                    return
                }
                
                var spatialElements: [SpatialTextElement] = []
                
                for observation in observations {
                    let candidates = observation.topCandidates(3)
                    for candidate in candidates {
                        let element = SpatialTextElement(
                            text: candidate.string,
                            confidence: candidate.confidence,
                            boundingBox: observation.boundingBox,
                            normalizedY: 1.0 - observation.boundingBox.origin.y // Flip Y coordinate
                        )
                        spatialElements.append(element)
                    }
                }
                
                // Sort by position (top to bottom, left to right)
                spatialElements.sort { first, second in
                    if abs(first.normalizedY - second.normalizedY) < 0.05 {
                        return first.boundingBox.origin.x < second.boundingBox.origin.x
                    }
                    return first.normalizedY > second.normalizedY
                }
                
                continuation.resume(returning: spatialElements)
            }
            
            // Configure for maximum accuracy
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.minimumTextHeight = 0.008
            request.customWords = [
                "total", "subtotal", "tax", "amount", "due", "cash", "card", 
                "visa", "mastercard", "amex", "change", "receipt", "invoice"
            ]
            
            do {
                try requestHandler.perform([request])
            } catch {
                print("OCR Error: \(error)")
                continuation.resume(returning: nil)
            }
        }
    }
    
    // MARK: - Receipt Zone Analysis
    
    private func analyzeReceiptZones(_ elements: [SpatialTextElement]) async -> ReceiptZones {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // More aggressive zone detection - expand footer zone
                let zones = ReceiptZones(
                    header: elements.filter { $0.normalizedY > 0.70 },      // Top 30%
                    body: elements.filter { $0.normalizedY > 0.15 && $0.normalizedY <= 0.70 }, // Middle 55%
                    footer: elements.filter { $0.normalizedY <= 0.15 },     // Bottom 15%
                    all: elements
                )
                
                print("=== RECEIPT ZONE ANALYSIS ===")
                print("Header elements: \(zones.header.count)")
                print("Body elements: \(zones.body.count)")
                print("Footer elements: \(zones.footer.count)")
                
                // Debug: Print footer elements to see what's there
                print("Footer elements text:")
                for element in zones.footer {
                    print("  '\(element.text)' at y:\(element.normalizedY)")
                }
                print("=============================")
                
                continuation.resume(returning: zones)
            }
        }
    }
    
    // MARK: - Intelligent Field Extraction
    
    private func extractReceiptFields(from zones: ReceiptZones) async -> ExtractedFields {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let fields = ExtractedFields(
                    merchant: self.extractMerchantName(from: zones.header),
                    total: self.extractTotalAmount(from: zones),
                    date: self.extractDate(from: zones.all),
                    subtotal: self.extractSubtotal(from: zones.body),
                    tax: self.extractTax(from: zones.body),
                    paymentMethod: self.extractPaymentMethod(from: zones.footer),
                    lineItems: self.extractLineItems(from: zones.body)
                )
                
                print("=== EXTRACTED FIELDS ===")
                print("Merchant: \(fields.merchant?.value ?? "None") (confidence: \(fields.merchant?.confidence ?? 0))")
                print("Total: $\(fields.total?.value ?? 0) (confidence: \(fields.total?.confidence ?? 0))")
                print("Date: \(fields.date?.value ?? Date()) (confidence: \(fields.date?.confidence ?? 0))")
                print("========================")
                
                continuation.resume(returning: fields)
            }
        }
    }
    
    private func extractTotalAmount(from zones: ReceiptZones) -> ConfidenceValue<Double>? {
        var candidates: [(amount: Double, confidence: Float, priority: Int, context: String)] = []
        
        // Define keywords that indicate total amounts
        let totalKeywords = ["total", "amount due", "balance", "grand total", "amount", "due"]
        let subtotalKeywords = ["subtotal", "sub total", "sub-total"]
        
        // Search in all zones but prioritize by location and context
        let searchZones = [(zones.footer, "footer"), (zones.body, "body"), (zones.header, "header")]
        
        for (zone, zoneName) in searchZones {
            for element in zone {
                let text = element.text.lowercased()
                let amounts = extractAmountsFromText(text)
                
                for amount in amounts {
                    var priority = 1
                    var confidence = element.confidence
                    let context = "\(zoneName): '\(element.text)'"
                    
                    // Enhanced priority scoring
                    if totalKeywords.contains(where: { text.contains($0) }) {
                        if zoneName == "footer" {
                            priority = 15 // Highest priority for footer totals
                        } else if zoneName == "body" {
                            priority = 12 // High priority for body totals
                        } else {
                            priority = 8 // Lower priority for header totals
                        }
                        confidence += 0.3
                    } else if subtotalKeywords.contains(where: { text.contains($0) }) {
                        priority = 6 // Subtotals are important but not final
                        confidence += 0.1
                    } else if text.contains("tax") && !text.contains("total") {
                        priority = 3 // Tax amounts
                    } else if text.contains("change") || text.contains("cash") {
                        priority = 2 // Payment amounts, not totals
                    } else {
                        // Zone-based default priorities
                        if zoneName == "footer" {
                            priority = 9 // Footer amounts are likely important
                        } else if zoneName == "body" {
                            priority = 5 // Body amounts could be totals
                        } else {
                            priority = 2 // Header amounts unlikely to be totals
                        }
                    }
                    
                    // Special case: Look for the highest amount that's reasonable
                    if amount > 10.0 && amount < 500.0 && zoneName != "header" {
                        priority += 1 // Boost reasonable amounts
                    }
                    
                    // Boost confidence for amounts in expected ranges
                    if amount > 5.0 && amount < 1000.0 {
                        confidence += 0.1
                    }
                    
                    candidates.append((amount: amount, confidence: confidence, priority: priority, context: context))
                }
            }
        }
        
        // Remove duplicates (amounts within $0.25 of each other), keeping highest priority
        var uniqueCandidates: [(amount: Double, confidence: Float, priority: Int, context: String)] = []
        for candidate in candidates {
            if let existingIndex = uniqueCandidates.firstIndex(where: { abs($0.amount - candidate.amount) < 0.25 }) {
                // Keep the one with higher priority
                if candidate.priority > uniqueCandidates[existingIndex].priority {
                    uniqueCandidates[existingIndex] = candidate
                }
            } else {
                uniqueCandidates.append(candidate)
            }
        }
        
        // Sort by priority first, then confidence, then amount (higher amounts preferred)
        uniqueCandidates.sort { first, second in
            if first.priority != second.priority {
                return first.priority > second.priority
            }
            if abs(first.confidence - second.confidence) > 0.1 {
                return first.confidence > second.confidence
            }
            return first.amount > second.amount // Prefer higher amounts when priority/confidence are similar
        }
        
        print("Total amount candidates:")
        for candidate in uniqueCandidates.prefix(5) {
            print("  $\(candidate.amount) (p:\(candidate.priority), c:\(String(format: "%.2f", candidate.confidence))) - \(candidate.context)")
        }
        
        guard let best = uniqueCandidates.first else { return nil }
        return ConfidenceValue(value: best.amount, confidence: best.confidence)
    }
    
    private func extractAmountsFromText(_ text: String) -> [Double] {
        var amounts: [Double] = []
        
        let patterns = [
            #"\$\s*(\d+(?:,\d{3})*(?:\.\d{2})?)"#,  // $123.45 or $1,234.56
            #"(\d+(?:,\d{3})*\.\d{2})\s*\$?"#,       // 123.45$ or 123.45
            #"(\d+\.\d{2})"#                         // Simple decimal
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let matches = regex.matches(in: text, range: NSRange(location: 0, length: text.utf16.count))
                
                for match in matches {
                    if match.numberOfRanges >= 2 {
                        if let range = Range(match.range(at: 1), in: text) {
                            let amountString = String(text[range]).replacingOccurrences(of: ",", with: "")
                            if let amount = Double(amountString), amount > 0 {
                                amounts.append(amount)
                            }
                        }
                    }
                }
            }
        }
        
        return amounts
    }
    
    private func extractMerchantName(from headerElements: [SpatialTextElement]) -> ConfidenceValue<String>? {
        for element in headerElements.prefix(3) {
            let text = element.text.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip if it looks like an amount, date, or address
            let skipPatterns = [
                #"\$\d+"#,
                #"\d{1,2}[/-]\d{1,2}[/-]\d"#,
                #"^\d+$"#,
                #"tel:|phone:|www\.|\.com"#
            ]
            
            let shouldSkip = skipPatterns.contains { pattern in
                (try? NSRegularExpression(pattern: pattern, options: .caseInsensitive))?.firstMatch(
                    in: text.lowercased(),
                    range: NSRange(location: 0, length: text.lowercased().utf16.count)
                ) != nil
            }
            
            if !shouldSkip && text.count > 2 && text.count < 60 && element.confidence > 0.3 {
                return ConfidenceValue(value: text, confidence: element.confidence)
            }
        }
        
        return nil
    }
    
    private func extractDate(from elements: [SpatialTextElement]) -> ConfidenceValue<Date>? {
        let today = Date()
        
        for element in elements {
            let text = element.text.lowercased()
            
            let patterns = [
                #"(\d{1,2})[/-](\d{1,2})[/-](\d{4})"#,
                #"(\d{1,2})[/-](\d{1,2})[/-](\d{2})"#,
                #"(\w{3})\s+(\d{1,2}),?\s+(\d{4})"#
            ]
            
            for pattern in patterns {
                if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                    if let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: text.utf16.count)) {
                        if let range = Range(match.range, in: text) {
                            let dateString = String(text[range])
                            
                            let formatters = [
                                DateFormatter().then { $0.dateFormat = "MM/dd/yyyy" },
                                DateFormatter().then { $0.dateFormat = "MM/dd/yy" },
                                DateFormatter().then { $0.dateFormat = "MMM dd, yyyy" }
                            ]
                            
                            for formatter in formatters {
                                if let parsedDate = formatter.date(from: dateString) {
                                    let oneYearAgo = Calendar.current.date(byAdding: .year, value: -1, to: today) ?? today
                                    let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) ?? today
                                    
                                    if parsedDate >= oneYearAgo && parsedDate <= tomorrow {
                                        return ConfidenceValue(value: parsedDate, confidence: element.confidence)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        return ConfidenceValue(value: today, confidence: 0.1) // Default to today with low confidence
    }
    
    private func extractSubtotal(from elements: [SpatialTextElement]) -> ConfidenceValue<Double>? {
        for element in elements {
            let text = element.text.lowercased()
            if text.contains("subtotal") || text.contains("sub total") {
                let amounts = extractAmountsFromText(text)
                if let amount = amounts.first {
                    return ConfidenceValue(value: amount, confidence: element.confidence)
                }
            }
        }
        return nil
    }
    
    private func extractTax(from elements: [SpatialTextElement]) -> ConfidenceValue<Double>? {
        for element in elements {
            let text = element.text.lowercased()
            if text.contains("tax") && !text.contains("total") {
                let amounts = extractAmountsFromText(text)
                if let amount = amounts.first {
                    return ConfidenceValue(value: amount, confidence: element.confidence)
                }
            }
        }
        return nil
    }
    
    private func extractPaymentMethod(from elements: [SpatialTextElement]) -> ConfidenceValue<String>? {
        for element in elements {
            let text = element.text.lowercased()
            if text.contains("cash") {
                return ConfidenceValue(value: "Cash", confidence: element.confidence)
            } else if text.contains("visa") {
                return ConfidenceValue(value: "Visa", confidence: element.confidence)
            } else if text.contains("mastercard") || text.contains("master") {
                return ConfidenceValue(value: "Mastercard", confidence: element.confidence)
            } else if text.contains("amex") || text.contains("american express") {
                return ConfidenceValue(value: "American Express", confidence: element.confidence)
            }
        }
        return nil
    }
    
    private func extractLineItems(from elements: [SpatialTextElement]) -> [ReceiptItem] {
        // Simplified line item extraction - in a full implementation,
        // this would be much more sophisticated
        return []
    }
    
    // MARK: - Validation and Scoring
    
    private func validateAndScore(_ fields: ExtractedFields) async -> ReceiptData? {
        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                // Require minimum confidence for total amount
                guard let total = fields.total, total.confidence > 0.3 else {
                    print("Total amount confidence too low: \(fields.total?.confidence ?? 0)")
                    continuation.resume(returning: nil)
                    return
                }
                
                let merchant = fields.merchant?.value ?? "Unknown Merchant"
                let date = fields.date?.value ?? Date()
                let category = self.expenseManager.categorizeFromMerchant(merchant)
                
                let receiptData = ReceiptData(
                    amount: total.value,
                    date: date,
                    merchant: merchant,
                    category: category,
                    subtotal: fields.subtotal?.value,
                    tax: fields.tax?.value
                )
                
                continuation.resume(returning: receiptData)
            }
        }
    }
}

// MARK: - Data Structures

struct SpatialTextElement {
    let text: String
    let confidence: Float
    let boundingBox: CGRect
    let normalizedY: CGFloat // 0 = bottom, 1 = top
}

struct ReceiptZones {
    let header: [SpatialTextElement]
    let body: [SpatialTextElement]
    let footer: [SpatialTextElement]
    let all: [SpatialTextElement]
}

struct ConfidenceValue<T> {
    let value: T
    let confidence: Float
}

struct ExtractedFields {
    let merchant: ConfidenceValue<String>?
    let total: ConfidenceValue<Double>?
    let date: ConfidenceValue<Date>?
    let subtotal: ConfidenceValue<Double>?
    let tax: ConfidenceValue<Double>?
    let paymentMethod: ConfidenceValue<String>?
    let lineItems: [ReceiptItem]
}

struct ReceiptItem {
    let name: String
    let quantity: Int?
    let price: Double?
}

// MARK: - Receipt Data Model
struct ReceiptData {
    let amount: Double
    let date: Date
    let merchant: String?
    let category: ExpenseCategory
    let subtotal: Double?
    let tax: Double?
}

// MARK: - Camera View
struct CameraView: UIViewControllerRepresentable {
    let onImageCaptured: (UIImage) -> Void
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            return picker
        }
        
        picker.sourceType = .camera
        picker.cameraDevice = .rear
        picker.allowsEditing = false
        picker.cameraOverlayView = nil
        picker.showsCameraControls = true
        
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            defer {
                DispatchQueue.main.async {
                    picker.dismiss(animated: true)
                }
            }
            
            guard let image = info[.originalImage] as? UIImage else {
                print("Failed to get image from camera")
                return
            }
            
            parent.onImageCaptured(image)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            DispatchQueue.main.async {
                picker.dismiss(animated: true)
            }
        }
    }
}

// MARK: - Helper Extension
extension DateFormatter {
    func then(_ block: (DateFormatter) -> Void) -> DateFormatter {
        block(self)
        return self
    }
}

#Preview {
    ReceiptScannerView(expenseManager: ExpenseManager())
        .preferredColorScheme(.dark)
} 