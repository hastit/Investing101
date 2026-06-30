import SwiftUI

struct FlashcardView: View {
    let block: LessonBlock
    let onComplete: () -> Void
    
    @State private var currentCardIndex = 0
    @State private var isFlipped = false
    @State private var knownCards: Set<Int> = []
    @State private var isComplete = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var pairs: [MatchPair] {
        content.pairs ?? []
    }
    
    private var question: String {
        content.question ?? "Révise ces concepts"
    }
    
    private var currentCard: MatchPair? {
        guard currentCardIndex < pairs.count else { return nil }
        return pairs[currentCardIndex]
    }
    
    private var progress: Double {
        guard !pairs.isEmpty else { return 0 }
        return Double(knownCards.count) / Double(pairs.count)
    }
    
    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text(question)
                .font(.trading101Headline())
                .foregroundColor(Color.trading101.textPrimary)
                .multilineTextAlignment(.center)
            
            HStack(spacing: Spacing.sm) {
                ForEach(0..<pairs.count, id: \.self) { index in
                    Circle()
                        .fill(knownCards.contains(index) ? Color.trading101.success : Color.trading101.cardBackgroundLight)
                        .frame(width: 10, height: 10)
                }
            }
            
            if let card = currentCard {
                FlashcardCardView(
                    front: card.left,
                    back: card.right,
                    isFlipped: isFlipped,
                    onTap: { flipCard() }
                )
                .padding(.vertical, Spacing.xl)
            }
            
            if isFlipped {
                HStack(spacing: Spacing.lg) {
                    FlashcardButton(
                        title: "À revoir",
                        icon: "arrow.counterclockwise",
                        color: Color.trading101.warning,
                        action: { markCard(known: false) }
                    )
                    
                    FlashcardButton(
                        title: "Je sais !",
                        icon: "checkmark",
                        color: Color.trading101.success,
                        action: { markCard(known: true) }
                    )
                }
            } else {
                Text("Tape pour révéler la réponse")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
            }
            
            Spacer()
            
            if isComplete {
                VStack(spacing: Spacing.md) {
                    Text("🎉 Révision terminée !")
                        .font(.trading101Headline())
                        .foregroundColor(Color.trading101.success)
                    
                    Text("\(knownCards.count)/\(pairs.count) cartes maîtrisées")
                        .font(.trading101Body())
                        .foregroundColor(Color.trading101.textSecondary)
                    
                    ContinueButton(action: onComplete)
                }
                .transition(.scaleAndFade)
            }
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.trading101.background)
    }
    
    private func flipCard() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            isFlipped.toggle()
        }
    }
    
    private func markCard(known: Bool) {
        if known {
            knownCards.insert(currentCardIndex)
        }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isFlipped = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if currentCardIndex < pairs.count - 1 {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    currentCardIndex += 1
                }
            } else if knownCards.count == pairs.count {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isComplete = true
                }
            } else {
                if let firstUnknown = (0..<pairs.count).first(where: { !knownCards.contains($0) }) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        currentCardIndex = firstUnknown
                    }
                }
            }
        }
    }
}

// MARK: - Flashcard Card View

struct FlashcardCardView: View {
    let front: String
    let back: String
    let isFlipped: Bool
    let onTap: () -> Void
    
    var body: some View {
        ZStack {
            CardSide(text: front, isBack: false)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? -90 : 0), axis: (x: 0, y: 1, z: 0))
            
            CardSide(text: back, isBack: true)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : 90), axis: (x: 0, y: 1, z: 0))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .onTapGesture(perform: onTap)
    }
}

struct CardSide: View {
    let text: String
    let isBack: Bool
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            Text(isBack ? "RÉPONSE" : "CONCEPT")
                .font(.trading101Caption())
                .foregroundColor(isBack ? Color.trading101.success : Color.trading101.secondary)
            
            Text(text)
                .font(.trading101Headline())
                .foregroundColor(Color.trading101.textPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.extraLarge)
                .fill(Color.trading101.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.extraLarge)
                .stroke(isBack ? Color.trading101.success : Color.trading101.secondary, lineWidth: 2)
        )
        .cardShadow()
    }
}

// MARK: - Flashcard Button

struct FlashcardButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                Text(title)
                    .font(.trading101Caption())
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .frame(height: 80)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(color.opacity(0.15))
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .stroke(color, lineWidth: 2)
            )
        }
        .buttonStyle(BounceButtonStyle())
    }
}

#Preview {
    let block = LessonBlock(
        id: "flashcard_test",
        type: .exercise,
        exerciseType: .flashcards,
        xp: 10,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Révise ces termes d'investissement",
            options: nil,
            correctAnswer: nil,
            explanation: nil,
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: [
                MatchPair(left: "Actionnaire", right: "Propriétaire d'une partie de l'entreprise"),
                MatchPair(left: "Dividende", right: "Part des profits versée aux actionnaires"),
                MatchPair(left: "Plus-value", right: "Gain réalisé à la vente d'un actif"),
                MatchPair(left: "ETF", right: "Fonds qui réplique un indice boursier")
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
    
    return FlashcardView(block: block, onComplete: {})
}
