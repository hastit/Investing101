import SwiftUI

// MARK: - Teaching Card

struct TeachingCard: View {
    let title: String?
    let text: String
    let onContinue: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            if let title = title {
                Text(title)
                    .font(.trading101Headline())
                    .foregroundColor(Color.trading101.textPrimary)
            }
            
            Text(text)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textSecondary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            ContinueButton(action: onContinue)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.trading101.background)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isVisible = true
            }
        }
    }
}

// MARK: - Question Card

struct QuestionCard<Content: View>: View {
    let question: String
    let scenario: String?
    let content: () -> Content
    
    @State private var isVisible = false
    
    init(question: String, scenario: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.question = question
        self.scenario = scenario
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            if let scenario = scenario {
                Text(scenario)
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textSecondary)
                    .padding(Spacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: CornerRadius.medium)
                            .fill(Color.trading101.cardBackground)
                    )
            }
            
            Text(question)
                .font(.trading101Headline())
                .foregroundColor(Color.trading101.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            
            content()
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 20)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isVisible = true
            }
        }
    }
}

// MARK: - Feedback Card

struct FeedbackCard: View {
    let isCorrect: Bool
    let explanation: String
    let xpEarned: Int
    let onContinue: () -> Void
    
    @State private var isVisible = false
    @State private var showXP = false
    
    var body: some View {
        VStack(spacing: Spacing.lg) {
            HStack(spacing: Spacing.md) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
                
                Text(isCorrect ? "Correct !" : "Pas tout à fait...")
                    .font(.trading101Headline())
                    .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
                
                Spacer()
                
                if isCorrect && showXP {
                    XPBadge(xp: xpEarned)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            
            Text(explanation)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            
            ContinueButton(action: onContinue)
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(isCorrect ? Color.trading101.success.opacity(0.1) : Color.trading101.error.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .stroke(isCorrect ? Color.trading101.success : Color.trading101.error, lineWidth: 2)
        )
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 50)
        .onAppear {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                isVisible = true
            }
            if isCorrect {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.3)) {
                    showXP = true
                }
            }
        }
    }
}

// MARK: - XP Badge

struct XPBadge: View {
    let xp: Int
    
    var body: some View {
        HStack(spacing: Spacing.xs) {
            Text("+\(xp)")
                .font(.trading101XP())
                .foregroundColor(Color.trading101.xpGold)
            Text("XP")
                .font(.trading101Caption())
                .foregroundColor(Color.trading101.xpGold)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(
            Capsule()
                .fill(Color.trading101.xpGold.opacity(0.2))
        )
    }
}

// MARK: - Drag Item Card

struct DragItemCard: View {
    let text: String
    let isPlaced: Bool
    let category: String?
    
    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 14))
                .foregroundColor(Color.trading101.textMuted)
            
            Text(text)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textPrimary)
            
            Spacer()
            
            if let category = category {
                Text(category)
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.secondary)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, Spacing.xs)
                    .background(
                        Capsule()
                            .fill(Color.trading101.secondary.opacity(0.2))
                    )
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(Color.trading101.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .stroke(isPlaced ? Color.trading101.secondary : Color.trading101.cardBackgroundLight, lineWidth: 1)
        )
    }
}

// MARK: - Category Drop Zone

struct CategoryDropZone: View {
    let category: Category
    let items: [DragItem]
    let isHighlighted: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(category.name)
                .font(.trading101BodyBold())
                .foregroundColor(Color.trading101.textPrimary)
            
            VStack(spacing: Spacing.sm) {
                if items.isEmpty {
                    Text("Glisser ici")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textMuted)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                } else {
                    ForEach(items) { item in
                        Text(item.text)
                            .font(.trading101Body())
                            .foregroundColor(Color.trading101.textPrimary)
                            .padding(Spacing.sm)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: CornerRadius.small)
                                    .fill(Color.trading101.cardBackgroundLight)
                            )
                    }
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 80)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(Color.trading101.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(
                        isHighlighted ? Color.trading101.secondary : Color.trading101.cardBackgroundLight,
                        style: StrokeStyle(lineWidth: 2, dash: [5])
                    )
            )
        }
    }
}

// MARK: - Order Step Card

struct OrderStepCard: View {
    let index: Int
    let text: String
    let isLocked: Bool
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Text("\(index)")
                .font(.trading101BodyBold())
                .foregroundColor(isLocked ? Color.trading101.textMuted : Color.trading101.secondary)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isLocked ? Color.trading101.cardBackgroundLight : Color.trading101.secondary.opacity(0.2))
                )
            
            Text(text)
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textPrimary)
            
            Spacer()
            
            if !isLocked {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: 14))
                    .foregroundColor(Color.trading101.textMuted)
            }
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .fill(Color.trading101.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.medium)
                .stroke(Color.trading101.cardBackgroundLight, lineWidth: 1)
        )
    }
}

// MARK: - Previews

#Preview("Teaching Card") {
    TeachingCard(
        title: "Dépenser vs Investir",
        text: "Quand tu achètes un café à 5€, tu le bois et c'est fini. L'argent est parti.\n\nMais quand tu achètes une part d'Apple, tu possèdes un petit morceau d'une entreprise qui travaille pour toi.",
        onContinue: {}
    )
    .background(Color.trading101.background)
}

#Preview("Feedback Card") {
    VStack(spacing: 20) {
        FeedbackCard(
            isCorrect: true,
            explanation: "Un téléphone perd de la valeur dès que tu l'achètes. Dans un an, il vaudra moins.",
            xpEarned: 5,
            onContinue: {}
        )
        
        FeedbackCard(
            isCorrect: false,
            explanation: "Un téléphone perd de la valeur dès que tu l'achètes. Dans un an, il vaudra moins.",
            xpEarned: 0,
            onContinue: {}
        )
    }
    .padding()
    .background(Color.trading101.background)
}
