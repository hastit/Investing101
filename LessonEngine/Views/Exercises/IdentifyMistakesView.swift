import SwiftUI

struct IdentifyMistakesView: View {
    let block: LessonBlock
    let onAnswer: ([String]) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedMistakes: Set<String> = []
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var items: [DragItem] {
        content.items ?? []
    }
    
    private var question: String {
        content.question ?? "Identifie les erreurs"
    }
    
    private var scenario: String? {
        content.scenario
    }
    
    var body: some View {
        QuestionCard(question: question, scenario: scenario) {
            VStack(spacing: Spacing.lg) {
                Text("Tape sur les éléments incorrects")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
                
                VStack(spacing: Spacing.sm) {
                    ForEach(items) { item in
                        MistakeItemButton(
                            item: item,
                            isSelected: selectedMistakes.contains(item.id),
                            isCorrect: getItemCorrectness(item.id),
                            isShowingResult: isShowingFeedback,
                            action: { toggleMistake(item.id) }
                        )
                    }
                }
                
                if !selectedMistakes.isEmpty && !isShowingFeedback {
                    Text("\(selectedMistakes.count) erreur(s) identifiée(s)")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.secondary)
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
                        isEnabled: !selectedMistakes.isEmpty
                    )
                }
            }
        }
    }
    
    private func toggleMistake(_ itemId: String) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedMistakes.contains(itemId) {
                selectedMistakes.remove(itemId)
            } else {
                selectedMistakes.insert(itemId)
            }
        }
    }
    
    private func getItemCorrectness(_ itemId: String) -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .array(let correctMistakes) = correctAnswer {
            let isMistake = correctMistakes.contains(itemId)
            let wasSelected = selectedMistakes.contains(itemId)
            
            if isMistake && wasSelected {
                return true
            }
            if !isMistake && wasSelected {
                return false
            }
            if isMistake && !wasSelected {
                return false
            }
        }
        return nil
    }
    
    private func submitAnswer() {
        let answerResult = onAnswer(Array(selectedMistakes))
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
}

// MARK: - Mistake Item Button

struct MistakeItemButton: View {
    let item: DragItem
    let isSelected: Bool
    let isCorrect: Bool?
    let isShowingResult: Bool
    let action: () -> Void
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.2) : Color.trading101.error.opacity(0.2)
            }
            return Color.trading101.cardBackground
        }
        return isSelected ? Color.trading101.error.opacity(0.2) : Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
            return Color.trading101.cardBackgroundLight
        }
        return isSelected ? Color.trading101.error : Color.trading101.cardBackgroundLight
    }
    
    private var strikethrough: Bool {
        isSelected && !isShowingResult
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: isSelected ? "exclamationmark.triangle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? Color.trading101.error : Color.trading101.textMuted)
                
                Text(item.text)
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textPrimary)
                    .strikethrough(strikethrough, color: Color.trading101.error)
                
                Spacer()
                
                if isShowingResult {
                    if let isCorrect = isCorrect {
                        Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
                    }
                }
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
        id: "mistakes_test",
        type: .exercise,
        exerciseType: .identifyMistakes,
        xp: 6,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Identifie les erreurs dans ce raisonnement d'investissement :",
            options: nil,
            correctAnswer: .array(["item2", "item4"]),
            explanation: "Investir tout dans une seule action et timer le marché sont des erreurs classiques.",
            items: [
                DragItem(id: "item1", text: "Diversifier son portefeuille"),
                DragItem(id: "item2", text: "Mettre 100% dans une seule action"),
                DragItem(id: "item3", text: "Investir régulièrement"),
                DragItem(id: "item4", text: "Vendre quand le marché baisse"),
                DragItem(id: "item5", text: "Penser long terme")
            ],
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: nil,
            scenario: "Un ami te dit comment il investit. Trouve les erreurs.",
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
    
    return IdentifyMistakesView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 6, explanation: "Bien vu!", correctAnswer: nil) },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
