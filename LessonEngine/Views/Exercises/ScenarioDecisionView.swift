import SwiftUI

struct ScenarioDecisionView: View {
    let block: LessonBlock
    let onAnswer: (String) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedOption: String?
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @State private var shakeWrongAnswer = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var options: [AnswerOption] {
        content.options ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    private var scenario: String? {
        content.scenario
    }
    
    var body: some View {
        QuestionCard(question: question, scenario: scenario) {
            VStack(spacing: Spacing.md) {
                ForEach(options) { option in
                    ScenarioOptionButton(
                        option: option,
                        isSelected: selectedOption == option.id,
                        isCorrect: getOptionCorrectness(option.id),
                        isShowingResult: isShowingFeedback,
                        action: {
                            selectOption(option.id)
                        }
                    )
                    .shake(trigger: shakeWrongAnswer && selectedOption == option.id && result?.isCorrect == false)
                }
                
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
                        title: "DÉCIDER",
                        icon: "🎯",
                        action: submitAnswer,
                        isEnabled: selectedOption != nil
                    )
                }
            }
        }
    }
    
    private func selectOption(_ optionId: String) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedOption = optionId
        }
    }
    
    private func submitAnswer() {
        guard let selected = selectedOption else { return }
        
        let answerResult = onAnswer(selected)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
        
        if !answerResult.isCorrect {
            shakeWrongAnswer = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeWrongAnswer = false
            }
        }
    }
    
    private func getOptionCorrectness(_ optionId: String) -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .single(let correct) = correctAnswer {
            if optionId == correct {
                return true
            }
            if optionId == selectedOption && optionId != correct {
                return false
            }
        }
        return nil
    }
}

// MARK: - Scenario Option Button

struct ScenarioOptionButton: View {
    let option: AnswerOption
    let isSelected: Bool
    let isCorrect: Bool?
    let isShowingResult: Bool
    let action: () -> Void
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.15) : Color.trading101.error.opacity(0.15)
            }
        }
        return isSelected ? Color.trading101.accent.opacity(0.15) : Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return isSelected ? Color.trading101.accent : Color.trading101.cardBackgroundLight
    }
    
    private var iconName: String {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill"
            }
        }
        return isSelected ? "largecircle.fill.circle" : "circle"
    }
    
    private var iconColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return isSelected ? Color.trading101.accent : Color.trading101.textMuted
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: iconName)
                    .font(.system(size: 22))
                    .foregroundColor(iconColor)
                
                Text(option.text)
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textPrimary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isShowingResult)
    }
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .scenarioDecision,
        xp: 7,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Combien vas-tu recevoir ?",
            options: [
                AnswerOption(id: "a", text: "Une part du million"),
                AnswerOption(id: "b", text: "1 050€ (ton prêt + 5% d'intérêts)"),
                AnswerOption(id: "c", text: "1 000€ seulement")
            ],
            correctAnswer: .single("b"),
            explanation: "En tant que créancier, tu reçois seulement ce qui était convenu.",
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: nil,
            scenario: "Tu prêtes 1 000€ à une entreprise avec 5% d'intérêt par an. L'entreprise fait un profit record de 1 million d'euros cette année.",
            inputType: nil,
            tolerance: nil,
            unit: nil,
            hint: nil,
            budget: nil,
            availableAssets: nil,
            feedbackRules: nil,
            imageUrl: nil,
            imagePlaceholder: nil
        )
    )
    
    return ScenarioDecisionView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 7, explanation: "Correct!", correctAnswer: "b") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
