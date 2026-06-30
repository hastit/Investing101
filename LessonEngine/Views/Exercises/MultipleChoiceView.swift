import SwiftUI

struct MultipleChoiceView: View {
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
                    AnswerOptionButton(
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
                        title: "VÉRIFIER",
                        icon: nil,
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

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .multipleChoice,
        xp: 5,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Tu achètes un nouveau téléphone à 800€. Est-ce un investissement ?",
            options: [
                AnswerOption(id: "a", text: "Oui, c'est un investissement"),
                AnswerOption(id: "b", text: "Non, c'est une dépense"),
                AnswerOption(id: "c", text: "Ça dépend de la marque")
            ],
            correctAnswer: .single("b"),
            explanation: "Un téléphone perd de la valeur dès que tu l'achètes.",
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: nil,
            scenario: nil,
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
    
    return MultipleChoiceView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 5, explanation: "Correct!", correctAnswer: "b") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
