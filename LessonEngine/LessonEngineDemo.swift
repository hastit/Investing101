import SwiftUI

// MARK: - Demo App Entry Point

@main
struct LessonEngineDemoApp: App {
    var body: some Scene {
        WindowGroup {
            LessonEngineDemo()
        }
    }
}

// MARK: - Demo View

struct LessonEngineDemo: View {
    @State private var isShowingLesson = false
    @State private var selectedLesson: LessonData?
    @State private var totalXP: Int = 0
    @State private var completedLessons: Set<String> = []
    
    private let sampleLessons = SampleLessonData.chapter1Lessons
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.trading101.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        HeaderView(totalXP: totalXP)
                        
                        ChapterCard(
                            title: "Chapitre 1",
                            subtitle: "Pourquoi les investissements créent de la valeur",
                            icon: "💡",
                            progress: Double(completedLessons.count) / Double(sampleLessons.count),
                            lessonsCompleted: completedLessons.count,
                            totalLessons: sampleLessons.count
                        )
                        
                        VStack(spacing: Spacing.md) {
                            ForEach(sampleLessons) { lesson in
                                LessonButton(
                                    lesson: lesson,
                                    isCompleted: completedLessons.contains(lesson.id),
                                    isLocked: !canAccessLesson(lesson),
                                    action: {
                                        if canAccessLesson(lesson) {
                                            selectedLesson = lesson
                                            isShowingLesson = true
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                    }
                    .padding(.bottom, Spacing.xxl)
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $isShowingLesson) {
                if let lesson = selectedLesson {
                    LessonPlayerView(
                        lesson: lesson,
                        onClose: {
                            isShowingLesson = false
                        },
                        onComplete: { completedLesson, xpEarned in
                            totalXP += xpEarned
                            completedLessons.insert(completedLesson.id)
                            isShowingLesson = false
                        }
                    )
                }
            }
        }
    }
    
    private func canAccessLesson(_ lesson: LessonData) -> Bool {
        if lesson.prerequisites.isEmpty {
            return true
        }
        return lesson.prerequisites.allSatisfy { completedLessons.contains($0) }
    }
}

// MARK: - Header View

struct HeaderView: View {
    let totalXP: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Trading101")
                    .font(.trading101Title())
                    .foregroundColor(Color.trading101.textPrimary)
                Text("Apprends à investir")
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textSecondary)
            }
            
            Spacer()
            
            HStack(spacing: Spacing.sm) {
                Image(systemName: "bolt.fill")
                    .foregroundColor(Color.trading101.xpGold)
                Text("\(totalXP)")
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.xpGold)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .background(
                Capsule()
                    .fill(Color.trading101.xpGold.opacity(0.2))
            )
        }
        .padding(Spacing.lg)
    }
}

// MARK: - Chapter Card

struct ChapterCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let progress: Double
    let lessonsCompleted: Int
    let totalLessons: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text(icon)
                    .font(.system(size: 40))
                
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(title)
                        .font(.trading101Headline())
                        .foregroundColor(Color.trading101.textPrimary)
                    Text(subtitle)
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textSecondary)
                }
                
                Spacer()
            }
            
            HStack {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: CornerRadius.pill)
                            .fill(Color.trading101.cardBackgroundLight)
                        
                        RoundedRectangle(cornerRadius: CornerRadius.pill)
                            .fill(Color.trading101.primary)
                            .frame(width: geometry.size.width * progress)
                    }
                }
                .frame(height: 8)
                
                Text("\(lessonsCompleted)/\(totalLessons)")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
            }
        }
        .padding(Spacing.lg)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(Color.trading101.cardBackground)
        )
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - Lesson Button

struct LessonButton: View {
    let lesson: LessonData
    let isCompleted: Bool
    let isLocked: Bool
    let action: () -> Void
    
    private var statusIcon: String {
        if isCompleted {
            return "checkmark.circle.fill"
        } else if isLocked {
            return "lock.fill"
        } else {
            return "play.circle.fill"
        }
    }
    
    private var statusColor: Color {
        if isCompleted {
            return Color.trading101.success
        } else if isLocked {
            return Color.trading101.textMuted
        } else {
            return Color.trading101.secondary
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: statusIcon)
                    .font(.system(size: 28))
                    .foregroundColor(statusColor)
                
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(lesson.title)
                        .font(.trading101BodyBold())
                        .foregroundColor(isLocked ? Color.trading101.textMuted : Color.trading101.textPrimary)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: Spacing.md) {
                        Label(lesson.estimatedDuration, systemImage: "clock")
                        Label("\(lesson.xpReward) XP", systemImage: "bolt.fill")
                    }
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
                }
                
                Spacer()
                
                if !isLocked && !isCompleted {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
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
                    .stroke(
                        isCompleted ? Color.trading101.success.opacity(0.5) : Color.trading101.cardBackgroundLight,
                        lineWidth: 1
                    )
            )
            .opacity(isLocked ? 0.6 : 1)
        }
        .disabled(isLocked)
        .buttonStyle(BounceButtonStyle())
    }
}

// MARK: - Sample Lesson Data

struct SampleLessonData {
    static let chapter1Lessons: [LessonData] = [
        LessonData(
            id: "lesson_1_1",
            title: "Qu'est-ce qu'un investissement ?",
            xpReward: 30,
            estimatedDuration: "8-10 min",
            badgeUnlocked: nil,
            prerequisites: [],
            blocks: createLesson1_1Blocks(),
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
        ),
        LessonData(
            id: "lesson_1_2",
            title: "Posséder une entreprise vs prêter de l'argent",
            xpReward: 30,
            estimatedDuration: "8-10 min",
            badgeUnlocked: nil,
            prerequisites: ["lesson_1_1"],
            blocks: createLesson1_2Blocks(),
            finalQuiz: nil,
            completion: LessonCompletion(
                message: "Excellent !",
                xpEarned: 30,
                totalChapterXP: nil,
                badgeEarned: nil,
                chapterComplete: nil,
                nextLesson: "lesson_1_3",
                nextChapter: nil
            )
        ),
        LessonData(
            id: "lesson_1_3",
            title: "Comment une entreprise crée de la richesse",
            xpReward: 35,
            estimatedDuration: "10-12 min",
            badgeUnlocked: nil,
            prerequisites: ["lesson_1_2"],
            blocks: createLesson1_3Blocks(),
            finalQuiz: nil,
            completion: LessonCompletion(
                message: "Super !",
                xpEarned: 35,
                totalChapterXP: nil,
                badgeEarned: nil,
                chapterComplete: nil,
                nextLesson: "lesson_1_4",
                nextChapter: nil
            )
        ),
        LessonData(
            id: "lesson_1_4",
            title: "Pourquoi les investisseurs gagnent de l'argent",
            xpReward: 35,
            estimatedDuration: "8-10 min",
            badgeUnlocked: Badge(
                id: "badge_lesson_1_4",
                name: "Créateur de valeur",
                icon: "💎",
                description: "Tu comprends pourquoi les investissements créent de la richesse"
            ),
            prerequisites: ["lesson_1_3"],
            blocks: createLesson1_4Blocks(),
            finalQuiz: nil,
            completion: LessonCompletion(
                message: "Félicitations ! Chapitre 1 terminé !",
                xpEarned: 35,
                totalChapterXP: 130,
                badgeEarned: Badge(
                    id: "badge_lesson_1_4",
                    name: "Créateur de valeur",
                    icon: "💎",
                    description: "Tu comprends pourquoi les investissements créent de la richesse"
                ),
                chapterComplete: true,
                nextLesson: nil,
                nextChapter: "chapter_2"
            )
        )
    ]
    
    static func createLesson1_1Blocks() -> [LessonBlock] {
        [
            LessonBlock(
                id: "block_1_1_1",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "Dépenser vs Investir",
                    text: "Quand tu achètes un café à 5€, tu le bois et c'est fini. L'argent est parti.\n\nMais quand tu achètes une part d'Apple, tu possèdes un petit morceau d'une entreprise qui travaille pour toi. Ton argent peut grandir.",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_1_2",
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
                    explanation: "Un téléphone perd de la valeur dès que tu l'achètes. Dans un an, il vaudra moins. C'est une dépense, pas un investissement.",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_1_3",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "La règle d'or",
                    text: "Un investissement, c'est mettre de l'argent dans quelque chose qui peut te rapporter plus d'argent plus tard.\n\nUne dépense, c'est échanger de l'argent contre quelque chose qui perd de la valeur ou disparaît.",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_1_4",
                type: .exercise,
                exerciseType: .trueFalse,
                xp: 5,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Une montre de luxe à 10 000€ est un investissement car elle pourrait prendre de la valeur.",
                    options: nil,
                    correctAnswer: .boolean(false),
                    explanation: "Piège ! La plupart des montres perdent de la valeur. Seules quelques montres rares de collection prennent de la valeur. Pour un débutant, c'est une dépense.",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_1_5",
                type: .exercise,
                exerciseType: .dragAndDrop,
                xp: 5,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Classe ces achats : investissement ou dépense ?",
                    options: nil,
                    correctAnswer: nil,
                    explanation: "Les actions, ETF et immobilier locatif peuvent prendre de la valeur. Les concerts, vacances et voitures perdent leur valeur.",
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
                    pairs: nil, blanks: nil, correctOrder: nil, scenario: nil,
                    inputType: nil, tolerance: nil, unit: nil, hint: nil,
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            )
        ]
    }
    
    static func createLesson1_2Blocks() -> [LessonBlock] {
        [
            LessonBlock(
                id: "block_1_2_1",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "Deux façons d'investir",
                    text: "Imagine que ton ami ouvre une boulangerie. Tu peux l'aider de deux façons :\n\n🥐 Option 1 : Tu deviens associé (tu possèdes une partie de la boulangerie)\n\n💶 Option 2 : Tu lui prêtes de l'argent (il te rembourse avec des intérêts)",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_2_2",
                type: .exercise,
                exerciseType: .scenarioDecision,
                xp: 6,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Si tu deviens associé de la boulangerie à 20%, que se passe-t-il si elle fait 10 000€ de profit ?",
                    options: [
                        AnswerOption(id: "a", text: "Tu ne reçois rien"),
                        AnswerOption(id: "b", text: "Tu reçois 2 000€ (20% des profits)"),
                        AnswerOption(id: "c", text: "Tu reçois 10 000€")
                    ],
                    correctAnswer: .single("b"),
                    explanation: "En tant qu'associé à 20%, tu as droit à 20% des profits. 20% de 10 000€ = 2 000€. C'est comme ça que fonctionnent les actions !",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_2_3",
                type: .exercise,
                exerciseType: .matchPairs,
                xp: 6,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Associe chaque terme à sa définition :",
                    options: nil,
                    correctAnswer: nil,
                    explanation: "Les actions = propriété. Les obligations = prêt. Deux façons très différentes d'investir !",
                    items: nil, categories: nil, correctAnswers: nil,
                    pairs: [
                        MatchPair(left: "Actionnaire", right: "Propriétaire"),
                        MatchPair(left: "Créancier", right: "Prêteur"),
                        MatchPair(left: "Action", right: "Part de propriété"),
                        MatchPair(left: "Obligation", right: "Titre de dette")
                    ],
                    blanks: nil, correctOrder: nil, scenario: nil,
                    inputType: nil, tolerance: nil, unit: nil, hint: nil,
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            )
        ]
    }
    
    static func createLesson1_3Blocks() -> [LessonBlock] {
        [
            LessonBlock(
                id: "block_1_3_1",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "La machine à créer de la valeur",
                    text: "Une entreprise, c'est une machine :\n\n💰 Elle prend de l'argent (capital)\n🔧 Elle crée un produit ou service\n👥 Elle le vend à des clients\n📈 Elle fait du profit\n\nSi elle fait bien son travail, elle vaut de plus en plus.",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_3_2",
                type: .exercise,
                exerciseType: .orderSteps,
                xp: 6,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Remets dans l'ordre le cycle de création de richesse :",
                    options: nil,
                    correctAnswer: nil,
                    explanation: "Capital → Produit → Ventes → Profit → Croissance. C'est le cycle vertueux qui crée de la richesse !",
                    items: [
                        DragItem(id: "step1", text: "L'entreprise fait un profit"),
                        DragItem(id: "step2", text: "L'entreprise crée un produit"),
                        DragItem(id: "step3", text: "Les clients achètent"),
                        DragItem(id: "step4", text: "L'entreprise utilise le capital"),
                        DragItem(id: "step5", text: "L'entreprise grandit")
                    ],
                    categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: ["step4", "step2", "step3", "step1", "step5"],
                    scenario: nil, inputType: nil, tolerance: nil, unit: nil, hint: nil,
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_3_3",
                type: .exercise,
                exerciseType: .miniCalculation,
                xp: 6,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "La boulangerie fait 150 000€ de ventes. Ses coûts sont de 110 000€. Quel est son profit ?",
                    options: nil,
                    correctAnswer: .number(40000),
                    explanation: "150 000€ - 110 000€ = 40 000€ de profit. Le deuxième four a payé !",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: "number", tolerance: 0,
                    unit: "€", hint: "Profit = Ventes - Coûts",
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            )
        ]
    }
    
    static func createLesson1_4Blocks() -> [LessonBlock] {
        [
            LessonBlock(
                id: "block_1_4_1",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "Tu es co-propriétaire",
                    text: "Quand tu achètes une action, tu ne fais pas un pari au casino.\n\nTu deviens propriétaire d'une vraie entreprise avec de vrais employés, de vrais produits, et de vrais profits.\n\nSi l'entreprise grandit, ta part grandit aussi.",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_4_2",
                type: .exercise,
                exerciseType: .miniCalculation,
                xp: 7,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Tu possèdes 1% d'une entreprise qui vaut 1 million. L'entreprise double. Combien vaut ta part maintenant ?",
                    options: nil,
                    correctAnswer: .number(20000),
                    explanation: "Ta part était 1% de 1M = 10 000€. Maintenant c'est 1% de 2M = 20 000€. Ta richesse a doublé !",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: "number", tolerance: 0,
                    unit: "€", hint: "1% de 2 millions = ?",
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_4_3",
                type: .teaching,
                exerciseType: nil,
                xp: nil,
                content: BlockContent(
                    title: "Les deux façons de gagner",
                    text: "En tant qu'actionnaire, tu gagnes de l'argent de deux façons :\n\n📈 Plus-value : L'action vaut plus qu'à l'achat\n\n💵 Dividendes : L'entreprise te verse une partie de ses profits",
                    question: nil, options: nil, correctAnswer: nil, explanation: nil,
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_4_4",
                type: .exercise,
                exerciseType: .scenarioDecision,
                xp: 7,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Quel est ton gain total ?",
                    options: [
                        AnswerOption(id: "a", text: "50€"),
                        AnswerOption(id: "b", text: "55€"),
                        AnswerOption(id: "c", text: "5€")
                    ],
                    correctAnswer: .single("b"),
                    explanation: "Plus-value : 150€ - 100€ = 50€. Dividendes : 5€. Total : 55€. Tu as gagné avec la hausse ET les dividendes !",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil,
                    scenario: "Tu as acheté une action à 100€. Aujourd'hui elle vaut 150€. L'entreprise t'a aussi versé 5€ de dividendes.",
                    inputType: nil, tolerance: nil, unit: nil, hint: nil,
                    budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            ),
            LessonBlock(
                id: "block_1_4_5",
                type: .exercise,
                exerciseType: .trueFalse,
                xp: 7,
                content: BlockContent(
                    title: nil,
                    text: nil,
                    question: "Pour gagner de l'argent en investissant, tu dois travailler plus.",
                    options: nil,
                    correctAnswer: .boolean(false),
                    explanation: "C'est l'inverse ! En investissant, c'est ton argent qui travaille pour toi. Tu peux dormir pendant que tes investissements grandissent.",
                    items: nil, categories: nil, correctAnswers: nil, pairs: nil, blanks: nil,
                    correctOrder: nil, scenario: nil, inputType: nil, tolerance: nil, unit: nil,
                    hint: nil, budget: nil, availableAssets: nil, feedbackRules: nil,
                    imageUrl: nil, imagePlaceholder: nil
                )
            )
        ]
    }
}

// MARK: - Preview

#Preview {
    LessonEngineDemo()
}
