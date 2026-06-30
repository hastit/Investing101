import SwiftUI

struct MiniCalculationView: View {
    let block: LessonBlock
    let onAnswer: (Double) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var inputValue: String = ""
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @State private var shakeInput = false
    @FocusState private var isInputFocused: Bool
    
    private var content: BlockContent {
        block.content
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    private var hint: String? {
        content.hint
    }
    
    private var unit: String {
        content.unit ?? ""
    }
    
    var body: some View {
        QuestionCard(question: question, scenario: content.scenario) {
            VStack(spacing: Spacing.lg) {
                if let hint = hint {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(Color.trading101.xpGold)
                        Text(hint)
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textSecondary)
                    }
                    .padding(Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: CornerRadius.medium)
                            .fill(Color.trading101.xpGold.opacity(0.1))
                    )
                }
                
                HStack(spacing: Spacing.md) {
                    CalculatorInputField(
                        value: $inputValue,
                        unit: unit,
                        isCorrect: result?.isCorrect,
                        isShowingResult: isShowingFeedback
                    )
                    .focused($isInputFocused)
                    .shake(trigger: shakeInput)
                }
                
                CalculatorKeypad(
                    onKeyPress: { key in
                        handleKeyPress(key)
                    },
                    isDisabled: isShowingFeedback
                )
                
                Spacer()
                
                if isShowingFeedback, let result = result {
                    FeedbackCard(
                        isCorrect: result.isCorrect,
                        explanation: result.explanation,
                        xpEarned: result.xpEarned,
                        onContinue: onContinue
                    )
                    .transition(.slideFromBottom)
                } else {
                    PrimaryButton(
                        title: "VÉRIFIER",
                        icon: nil,
                        action: submitAnswer,
                        isEnabled: !inputValue.isEmpty && Double(inputValue) != nil
                    )
                }
            }
        }
    }
    
    private func handleKeyPress(_ key: String) {
        guard !isShowingFeedback else { return }
        
        switch key {
        case "delete":
            if !inputValue.isEmpty {
                inputValue.removeLast()
            }
        case "clear":
            inputValue = ""
        case ".":
            if !inputValue.contains(".") {
                inputValue += key
            }
        default:
            if inputValue.count < 12 {
                inputValue += key
            }
        }
    }
    
    private func submitAnswer() {
        isInputFocused = false
        
        guard let value = Double(inputValue) else { return }
        
        let answerResult = onAnswer(value)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
        
        if !answerResult.isCorrect {
            shakeInput = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeInput = false
            }
        }
    }
}

// MARK: - Calculator Input Field

struct CalculatorInputField: View {
    @Binding var value: String
    let unit: String
    let isCorrect: Bool?
    let isShowingResult: Bool
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return Color.trading101.secondary
    }
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.2) : Color.trading101.error.opacity(0.2)
            }
        }
        return Color.trading101.cardBackground
    }
    
    var body: some View {
        HStack(spacing: Spacing.sm) {
            TextField("0", text: $value)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundColor(Color.trading101.textPrimary)
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .disabled(isShowingResult)
            
            if !unit.isEmpty {
                Text(unit)
                    .font(.trading101Headline())
                    .foregroundColor(Color.trading101.textSecondary)
            }
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(backgroundColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .stroke(borderColor, lineWidth: 2)
        )
    }
}

// MARK: - Calculator Keypad

struct CalculatorKeypad: View {
    let onKeyPress: (String) -> Void
    let isDisabled: Bool
    
    private let keys: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        [".", "0", "delete"]
    ]
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: Spacing.sm) {
                    ForEach(row, id: \.self) { key in
                        CalculatorKey(key: key, onPress: onKeyPress, isDisabled: isDisabled)
                    }
                }
            }
        }
    }
}

struct CalculatorKey: View {
    let key: String
    let onPress: (String) -> Void
    let isDisabled: Bool
    
    private var displayText: String {
        switch key {
        case "delete": return "⌫"
        default: return key
        }
    }
    
    var body: some View {
        Button(action: { onPress(key) }) {
            Text(displayText)
                .font(.system(size: 24, weight: .medium, design: .rounded))
                .foregroundColor(Color.trading101.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .fill(Color.trading101.cardBackground)
                )
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isDisabled)
    }
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .miniCalculation,
        xp: 6,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "La boulangerie fait 150 000€ de ventes. Ses coûts sont de 110 000€. Quel est son profit ?",
            options: nil,
            correctAnswer: .number(40000),
            explanation: "150 000€ - 110 000€ = 40 000€ de profit.",
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: nil,
            scenario: nil,
            inputType: "number",
            tolerance: 0,
            unit: "€",
            hint: "Profit = Ventes - Coûts",
            budget: nil,
            availableAssets: nil,
            feedbackRules: nil,
            imageUrl: nil,
            imagePlaceholder: nil
        )
    )
    
    return MiniCalculationView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 6, explanation: "Parfait!", correctAnswer: "40000") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
