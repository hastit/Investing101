import SwiftUI

struct DragAndDropView: View {
    let block: LessonBlock
    let onAnswer: ([String: String]) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var itemPlacements: [String: String] = [:]
    @State private var unplacedItems: [DragItem] = []
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @State private var highlightedCategory: String?
    
    private var content: BlockContent {
        block.content
    }
    
    private var items: [DragItem] {
        content.items ?? []
    }
    
    private var categories: [Category] {
        content.categories ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.md) {
                    ForEach(categories) { category in
                        CategoryDropZone(
                            category: category,
                            items: getItemsForCategory(category.id),
                            isHighlighted: highlightedCategory == category.id
                        )
                        .onTapGesture {
                            if let lastUnplaced = unplacedItems.first {
                                placeItem(lastUnplaced, in: category.id)
                            }
                        }
                    }
                }
                
                if !unplacedItems.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Éléments à classer")
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textMuted)
                        
                        ForEach(unplacedItems) { item in
                            DragItemCard(
                                text: item.text,
                                isPlaced: false,
                                category: nil
                            )
                            .onTapGesture {
                                cycleItemCategory(item)
                            }
                        }
                    }
                }
                
                if !itemPlacements.isEmpty {
                    Button(action: resetPlacements) {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Recommencer")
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
                        isEnabled: unplacedItems.isEmpty
                    )
                }
            }
        }
        .onAppear {
            unplacedItems = items
        }
    }
    
    private func getItemsForCategory(_ categoryId: String) -> [DragItem] {
        items.filter { itemPlacements[$0.id] == categoryId }
    }
    
    private func placeItem(_ item: DragItem, in categoryId: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            itemPlacements[item.id] = categoryId
            unplacedItems.removeAll { $0.id == item.id }
        }
    }
    
    private func cycleItemCategory(_ item: DragItem) {
        let categoryIds = categories.map { $0.id }
        
        if let currentCategory = itemPlacements[item.id],
           let currentIndex = categoryIds.firstIndex(of: currentCategory) {
            let nextIndex = (currentIndex + 1) % categoryIds.count
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                itemPlacements[item.id] = categoryIds[nextIndex]
            }
        } else {
            if let firstCategory = categoryIds.first {
                placeItem(item, in: firstCategory)
            }
        }
    }
    
    private func resetPlacements() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            itemPlacements = [:]
            unplacedItems = items
        }
    }
    
    private func submitAnswer() {
        let answerResult = onAnswer(itemPlacements)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .dragAndDrop,
        xp: 5,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Classe ces achats : investissement ou dépense ?",
            options: nil,
            correctAnswer: nil,
            explanation: "Les actions et l'immobilier sont des investissements.",
            items: [
                DragItem(id: "item1", text: "Actions Apple"),
                DragItem(id: "item2", text: "Billet de concert"),
                DragItem(id: "item3", text: "Appartement locatif"),
                DragItem(id: "item4", text: "Vacances à Bali")
            ],
            categories: [
                Category(id: "invest", name: "Investissement"),
                Category(id: "expense", name: "Dépense")
            ],
            correctAnswers: [
                "item1": "invest",
                "item2": "expense",
                "item3": "invest",
                "item4": "expense"
            ],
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
    
    return DragAndDropView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 5, explanation: "Bravo!", correctAnswer: nil) },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
