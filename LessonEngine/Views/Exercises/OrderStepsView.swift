import SwiftUI

struct OrderStepsView: View {
    let block: LessonBlock
    let onAnswer: ([String]) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var orderedItems: [DragItem] = []
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var items: [DragItem] {
        content.items ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.sm) {
                    ForEach(Array(orderedItems.enumerated()), id: \.element.id) { index, item in
                        OrderableItemView(
                            index: index + 1,
                            item: item,
                            isCorrect: getItemCorrectness(item, at: index),
                            isShowingResult: isShowingFeedback,
                            onMoveUp: index > 0 ? { moveItem(from: index, to: index - 1) } : nil,
                            onMoveDown: index < orderedItems.count - 1 ? { moveItem(from: index, to: index + 1) } : nil
                        )
                    }
                }
                
                if !isShowingFeedback {
                    Button(action: shuffleItems) {
                        HStack {
                            Image(systemName: "shuffle")
                            Text("Mélanger")
                        }
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textSecondary)
                    }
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
                        isEnabled: true
                    )
                }
            }
        }
        .onAppear {
            orderedItems = items.shuffled()
        }
    }
    
    private func moveItem(from source: Int, to destination: Int) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            let item = orderedItems.remove(at: source)
            orderedItems.insert(item, at: destination)
        }
    }
    
    private func shuffleItems() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            orderedItems.shuffle()
        }
    }
    
    private func getItemCorrectness(_ item: DragItem, at index: Int) -> Bool? {
        guard isShowingFeedback, let correctOrder = content.correctOrder else { return nil }
        
        guard index < correctOrder.count else { return nil }
        return item.id == correctOrder[index]
    }
    
    private func submitAnswer() {
        let order = orderedItems.map { $0.id }
        let answerResult = onAnswer(order)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
}

// MARK: - Orderable Item View

struct OrderableItemView: View {
    let index: Int
    let item: DragItem
    let isCorrect: Bool?
    let isShowingResult: Bool
    let onMoveUp: (() -> Void)?
    let onMoveDown: (() -> Void)?
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.2) : Color.trading101.error.opacity(0.2)
            }
        }
        return Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return Color.trading101.cardBackgroundLight
    }
    
    private var numberColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return Color.trading101.secondary
    }
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Text("\(index)")
                .font(.trading101BodyBold())
                .foregroundColor(numberColor)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(numberColor.opacity(0.2))
                )
            
            Text(item.text)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textPrimary)
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            if !isShowingResult {
                VStack(spacing: 4) {
                    if let onMoveUp = onMoveUp {
                        Button(action: onMoveUp) {
                            Image(systemName: "chevron.up")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.trading101.textSecondary)
                        }
                    } else {
                        Color.clear.frame(width: 20, height: 14)
                    }
                    
                    if let onMoveDown = onMoveDown {
                        Button(action: onMoveDown) {
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.trading101.textSecondary)
                        }
                    } else {
                        Color.clear.frame(width: 20, height: 14)
                    }
                }
            } else if let isCorrect = isCorrect {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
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
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .orderSteps,
        xp: 6,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Remets dans l'ordre le cycle de création de richesse :",
            options: nil,
            correctAnswer: nil,
            explanation: "Capital → Produit → Ventes → Profit → Croissance.",
            items: [
                DragItem(id: "step1", text: "L'entreprise fait un profit"),
                DragItem(id: "step2", text: "L'entreprise crée un produit"),
                DragItem(id: "step3", text: "Les clients achètent le produit"),
                DragItem(id: "step4", text: "L'entreprise utilise le capital"),
                DragItem(id: "step5", text: "L'entreprise grandit")
            ],
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: nil,
            correctOrder: ["step4", "step2", "step3", "step1", "step5"],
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
    
    return OrderStepsView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 6, explanation: "Parfait!", correctAnswer: nil) },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
