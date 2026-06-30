import SwiftUI

struct MatchPairsView: View {
    let block: LessonBlock
    let onAnswer: ([String: String]) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedLeft: String?
    @State private var matches: [String: String] = [:]
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var pairs: [MatchPair] {
        content.pairs ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    private var leftItems: [String] {
        pairs.map { $0.left }
    }
    
    private var rightItems: [String] {
        pairs.map { $0.right }.shuffled()
    }
    
    @State private var shuffledRightItems: [String] = []
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                HStack(alignment: .top, spacing: Spacing.md) {
                    VStack(spacing: Spacing.sm) {
                        ForEach(leftItems, id: \.self) { item in
                            MatchItemButton(
                                text: item,
                                isSelected: selectedLeft == item,
                                isMatched: matches[item] != nil,
                                side: .left,
                                action: { selectLeft(item) }
                            )
                        }
                    }
                    
                    VStack(spacing: Spacing.sm) {
                        ForEach(shuffledRightItems, id: \.self) { item in
                            MatchItemButton(
                                text: item,
                                isSelected: false,
                                isMatched: matches.values.contains(item),
                                side: .right,
                                action: { selectRight(item) }
                            )
                        }
                    }
                }
                
                if !matches.isEmpty {
                    MatchedPairsView(matches: matches, onRemove: removeMatch)
                    
                    Button(action: resetMatches) {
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
                        isEnabled: matches.count == pairs.count
                    )
                }
            }
        }
        .onAppear {
            shuffledRightItems = rightItems.shuffled()
        }
    }
    
    private func selectLeft(_ item: String) {
        guard !isShowingFeedback else { return }
        guard matches[item] == nil else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            if selectedLeft == item {
                selectedLeft = nil
            } else {
                selectedLeft = item
            }
        }
    }
    
    private func selectRight(_ item: String) {
        guard !isShowingFeedback else { return }
        guard !matches.values.contains(item) else { return }
        guard let left = selectedLeft else { return }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            matches[left] = item
            selectedLeft = nil
        }
    }
    
    private func removeMatch(_ left: String) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            matches.removeValue(forKey: left)
        }
    }
    
    private func resetMatches() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            matches = [:]
            selectedLeft = nil
        }
    }
    
    private func submitAnswer() {
        let answerResult = onAnswer(matches)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
}

// MARK: - Match Item Button

struct MatchItemButton: View {
    let text: String
    let isSelected: Bool
    let isMatched: Bool
    let side: Side
    let action: () -> Void
    
    enum Side {
        case left, right
    }
    
    private var backgroundColor: Color {
        if isMatched {
            return Color.trading101.success.opacity(0.2)
        }
        if isSelected {
            return Color.trading101.secondary.opacity(0.2)
        }
        return Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isMatched {
            return Color.trading101.success
        }
        if isSelected {
            return Color.trading101.secondary
        }
        return Color.trading101.cardBackgroundLight
    }
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textPrimary)
                .multilineTextAlignment(side == .left ? .leading : .trailing)
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: side == .left ? .leading : .trailing)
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
        .disabled(isMatched)
    }
}

// MARK: - Matched Pairs View

struct MatchedPairsView: View {
    let matches: [String: String]
    let onRemove: (String) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Paires créées")
                .font(.trading101Caption())
                .foregroundColor(Color.trading101.textMuted)
            
            ForEach(Array(matches.keys), id: \.self) { left in
                if let right = matches[left] {
                    HStack {
                        Text(left)
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textPrimary)
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12))
                            .foregroundColor(Color.trading101.success)
                        
                        Text(right)
                            .font(.trading101Caption())
                            .foregroundColor(Color.trading101.textPrimary)
                        
                        Spacer()
                        
                        Button(action: { onRemove(left) }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color.trading101.textMuted)
                        }
                    }
                    .padding(Spacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: CornerRadius.small)
                            .fill(Color.trading101.cardBackgroundLight)
                    )
                }
            }
        }
    }
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .matchPairs,
        xp: 6,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Associe chaque terme à sa définition :",
            options: nil,
            correctAnswer: nil,
            explanation: "Les actions = propriété. Les obligations = prêt.",
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: [
                MatchPair(left: "Actionnaire", right: "Propriétaire"),
                MatchPair(left: "Créancier", right: "Prêteur"),
                MatchPair(left: "Action", right: "Part de propriété"),
                MatchPair(left: "Obligation", right: "Titre de dette")
            ],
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
    
    return MatchPairsView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 6, explanation: "Parfait!", correctAnswer: nil) },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
