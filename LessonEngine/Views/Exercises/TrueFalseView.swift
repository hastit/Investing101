import SwiftUI

struct TrueFalseView: View {
    let block: LessonBlock
    let onAnswer: (Bool) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedAnswer: Bool?
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @State private var shakeWrongAnswer = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                HStack(spacing: Spacing.md) {
                    TrueFalseButton(
                        isTrue: true,
                        isSelected: selectedAnswer == true,
                        isCorrect: getTrueCorrectness(),
                        isShowingResult: isShowingFeedback,
                        action: { selectAnswer(true) }
                    )
                    .shake(trigger: shakeWrongAnswer && selectedAnswer == true && result?.isCorrect == false)
                    
                    TrueFalseButton(
                        isTrue: false,
                        isSelected: selectedAnswer == false,
                        isCorrect: getFalseCorrectness(),
                        isShowingResult: isShowingFeedback,
                        action: { selectAnswer(false) }
                    )
                    .shake(trigger: shakeWrongAnswer && selectedAnswer == false && result?.isCorrect == false)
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
                        isEnabled: selectedAnswer != nil
                    )
                }
            }
        }
    }
    
    private func selectAnswer(_ value: Bool) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedAnswer = value
        }
    }
    
    private func submitAnswer() {
        guard let selected = selectedAnswer else { return }
        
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
    
    private func getTrueCorrectness() -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .boolean(let correct) = correctAnswer {
            if correct == true {
                return selectedAnswer == true ? true : nil
            }
            if selectedAnswer == true && correct == false {
                return false
            }
        }
        return nil
    }
    
    private func getFalseCorrectness() -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .boolean(let correct) = correctAnswer {
            if correct == false {
                return selectedAnswer == false ? true : nil
            }
            if selectedAnswer == false && correct == true {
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
        exerciseType: .trueFalse,
        xp: 5,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Une montre de luxe à 10 000€ est un investissement car elle pourrait prendre de la valeur.",
            options: nil,
            correctAnswer: .boolean(false),
            explanation: "La plupart des montres perdent de la valeur.",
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
    
    return TrueFalseView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Piège!", correctAnswer: "Faux") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
