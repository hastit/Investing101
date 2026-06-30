import SwiftUI

struct LessonPlayerView: View {
    let lesson: LessonData
    let onClose: () -> Void
    let onComplete: (LessonData, Int) -> Void
    
    @StateObject private var engine = LessonEngine()
    @State private var showingCloseConfirmation = false
    
    var body: some View {
        ZStack {
            Color.trading101.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                LessonProgressBar(
                    progress: engine.progress,
                    xpEarned: engine.sessionState.xpEarned,
                    onClose: { showingCloseConfirmation = true }
                )
                .padding(.top, 8)
                
                if engine.isLessonComplete {
                    LessonCompletionView(
                        lesson: lesson,
                        xpEarned: engine.sessionState.xpEarned,
                        correctAnswers: engine.sessionState.correctAnswers,
                        totalExercises: engine.exerciseBlocks.count,
                        badge: engine.sessionState.earnedBadge,
                        onContinue: {
                            onComplete(lesson, engine.sessionState.xpEarned)
                        }
                    )
                    .transition(.scaleAndFade)
                } else if let block = engine.currentBlock {
                    BlockRenderer(
                        block: block,
                        engine: engine,
                        onContinue: {
                            engine.continueToNextBlock()
                        }
                    )
                    .id(block.id)
                    .transition(.slideFromRight)
                }
            }
            
            if engine.isShowingBadge, let badge = engine.sessionState.earnedBadge {
                BadgeUnlockOverlay(
                    badge: badge,
                    onDismiss: { engine.dismissBadge() }
                )
                .transition(.opacity)
                .zIndex(100)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: engine.currentBlockIndex)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: engine.isLessonComplete)
        .onAppear {
            engine.loadLesson(lesson)
        }
        .confirmationDialog(
            "Quitter la leçon ?",
            isPresented: $showingCloseConfirmation,
            titleVisibility: .visible
        ) {
            Button("Quitter", role: .destructive) {
                onClose()
            }
            Button("Continuer", role: .cancel) {}
        } message: {
            Text("Ta progression ne sera pas sauvegardée.")
        }
    }
}

// MARK: - Lesson Completion View

struct LessonCompletionView: View {
    let lesson: LessonData
    let xpEarned: Int
    let correctAnswers: Int
    let totalExercises: Int
    let badge: Badge?
    let onContinue: () -> Void
    
    @State private var showContent = false
    @State private var showXPAnimation = false
    @State private var animatedXP: Int = 0
    @State private var showConfetti = false
    
    private var accuracy: Int {
        guard totalExercises > 0 else { return 0 }
        return Int((Double(correctAnswers) / Double(totalExercises)) * 100)
    }
    
    var body: some View {
        ZStack {
            ConfettiView(isActive: showConfetti)
            
            VStack(spacing: Spacing.xl) {
                Spacer()
                
                VStack(spacing: Spacing.lg) {
                    Text("🎉")
                        .font(.system(size: 80))
                        .scaleEffect(showContent ? 1 : 0.5)
                        .opacity(showContent ? 1 : 0)
                    
                    Text("Leçon terminée !")
                        .font(.trading101Title())
                        .foregroundColor(Color.trading101.textPrimary)
                        .opacity(showContent ? 1 : 0)
                    
                    Text(lesson.title)
                        .font(.trading101Body())
                        .foregroundColor(Color.trading101.textSecondary)
                        .opacity(showContent ? 1 : 0)
                }
                
                HStack(spacing: Spacing.xl) {
                    StatBox(
                        icon: "⚡",
                        value: "+\(animatedXP)",
                        label: "XP gagnés",
                        color: Color.trading101.xpGold
                    )
                    .opacity(showXPAnimation ? 1 : 0)
                    .offset(y: showXPAnimation ? 0 : 20)
                    
                    StatBox(
                        icon: "🎯",
                        value: "\(accuracy)%",
                        label: "Précision",
                        color: accuracy >= 80 ? Color.trading101.success : Color.trading101.secondary
                    )
                    .opacity(showXPAnimation ? 1 : 0)
                    .offset(y: showXPAnimation ? 0 : 20)
                }
                
                if let badge = badge {
                    BadgeEarnedCard(badge: badge)
                        .opacity(showXPAnimation ? 1 : 0)
                        .scaleEffect(showXPAnimation ? 1 : 0.8)
                }
                
                Spacer()
                
                PrimaryButton(
                    title: "CONTINUER",
                    icon: nil,
                    action: onContinue
                )
                .opacity(showXPAnimation ? 1 : 0)
                .padding(.horizontal, Spacing.lg)
                .padding(.bottom, Spacing.xl)
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showContent = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showConfetti = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showXPAnimation = true
            }
            
            animateXPCounter()
        }
    }
    
    private func animateXPCounter() {
        let duration: Double = 1.0
        let steps = 20
        let stepDuration = duration / Double(steps)
        let xpPerStep = xpEarned / steps
        
        for i in 1...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + stepDuration * Double(i)) {
                withAnimation(.linear(duration: stepDuration)) {
                    animatedXP = min(xpPerStep * i, xpEarned)
                }
            }
        }
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            Text(icon)
                .font(.system(size: 28))
            
            Text(value)
                .font(.trading101Headline())
                .foregroundColor(color)
            
            Text(label)
                .font(.trading101Caption())
                .foregroundColor(Color.trading101.textMuted)
        }
        .frame(width: 120)
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(Color.trading101.cardBackground)
        )
    }
}

// MARK: - Badge Earned Card

struct BadgeEarnedCard: View {
    let badge: Badge
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            Text(badge.icon)
                .font(.system(size: 40))
            
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Badge débloqué !")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.xpGold)
                
                Text(badge.name)
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.textPrimary)
            }
            
            Spacer()
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(Color.trading101.xpGold.opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .stroke(Color.trading101.xpGold, lineWidth: 2)
        )
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Badge Unlock Overlay

struct BadgeUnlockOverlay: View {
    let badge: Badge
    let onDismiss: () -> Void
    
    @State private var showBadge = false
    @State private var showGlow = false
    @State private var showText = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }
            
            VStack(spacing: Spacing.xl) {
                ZStack {
                    Circle()
                        .fill(Color.trading101.xpGold.opacity(0.3))
                        .frame(width: 200, height: 200)
                        .scaleEffect(showGlow ? 1.5 : 1)
                        .opacity(showGlow ? 0 : 0.5)
                    
                    Circle()
                        .fill(Color.trading101.xpGold.opacity(0.2))
                        .frame(width: 160, height: 160)
                    
                    Text(badge.icon)
                        .font(.system(size: 80))
                        .scaleEffect(showBadge ? 1 : 0)
                }
                .glow(color: Color.trading101.xpGold, radius: 30, isActive: showBadge)
                
                VStack(spacing: Spacing.md) {
                    Text("BADGE DÉBLOQUÉ !")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.xpGold)
                        .tracking(2)
                    
                    Text(badge.name)
                        .font(.trading101Title())
                        .foregroundColor(Color.trading101.textPrimary)
                    
                    if let description = badge.description {
                        Text(description)
                            .font(.trading101Body())
                            .foregroundColor(Color.trading101.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
                .opacity(showText ? 1 : 0)
                .offset(y: showText ? 0 : 20)
                
                PrimaryButton(
                    title: "GÉNIAL !",
                    icon: "🎉",
                    action: onDismiss,
                    style: .primary
                )
                .padding(.horizontal, Spacing.xxl)
                .opacity(showText ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                showBadge = true
            }
            
            withAnimation(.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                showGlow = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    showText = true
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let sampleLesson = LessonData(
        id: "lesson_1_1",
        title: "Qu'est-ce qu'un investissement ?",
        xpReward: 30,
        estimatedDuration: "8-10 minutes",
        badgeUnlocked: Badge(id: "badge_1", name: "Créateur de valeur", icon: "💎", description: "Tu comprends la création de valeur"),
        prerequisites: [],
        blocks: [
            LessonBlock(
                id: "block_1",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "Dépenser vs Investir",
                    text: "Quand tu achètes un café à 5€, tu le bois et c'est fini.\n\nMais quand tu achètes une part d'Apple, tu possèdes un petit morceau d'une entreprise qui travaille pour toi.",
                    question: nil,
                    options: nil,
                    correctAnswer: nil,
                    explanation: nil,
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
            ),
            LessonBlock(
                id: "block_2",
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
                    explanation: "Un téléphone perd de la valeur dès que tu l'achètes. Dans un an, il vaudra moins.",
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
        ],
        finalQuiz: nil,
        completion: LessonCompletion(
            message: "Bravo !",
            xpEarned: 30,
            totalChapterXP: nil,
            badgeEarned: nil,
            chapterComplete: nil,
            nextLesson: "lesson_1_2",
            nextChapter: nil
        )
    )
    
    return LessonPlayerView(
        lesson: sampleLesson,
        onClose: {},
        onComplete: { _, _ in }
    )
}
