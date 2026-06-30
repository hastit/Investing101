import SwiftUI
import Combine

// MARK: - Lesson Engine

@MainActor
class LessonEngine: ObservableObject {
    // MARK: - Published State
    @Published var currentLesson: LessonData?
    @Published var currentBlockIndex: Int = 0
    @Published var sessionState: LessonSessionState = LessonSessionState()
    @Published var isShowingFeedback: Bool = false
    @Published var feedbackResult: AnswerResult?
    @Published var isLessonComplete: Bool = false
    @Published var isShowingBadge: Bool = false
    
    // MARK: - Private State
    private var userProgress: UserProgress
    private let progressStorage: ProgressStorage
    
    // MARK: - Computed Properties
    var currentBlock: LessonBlock? {
        guard let lesson = currentLesson,
              currentBlockIndex < lesson.blocks.count else { return nil }
        return lesson.blocks[currentBlockIndex]
    }
    
    var totalBlocks: Int {
        currentLesson?.blocks.count ?? 0
    }
    
    var progress: Double {
        guard totalBlocks > 0 else { return 0 }
        return Double(currentBlockIndex) / Double(totalBlocks)
    }
    
    var exerciseBlocks: [LessonBlock] {
        currentLesson?.blocks.filter { $0.type == .exercise } ?? []
    }
    
    var isOnLastBlock: Bool {
        currentBlockIndex >= totalBlocks - 1
    }
    
    // MARK: - Init
    init(progressStorage: ProgressStorage = ProgressStorage.shared) {
        self.progressStorage = progressStorage
        self.userProgress = progressStorage.loadProgress()
    }
    
    // MARK: - Lesson Loading
    func loadLesson(_ lesson: LessonData) {
        currentLesson = lesson
        currentBlockIndex = 0
        sessionState = LessonSessionState()
        sessionState.totalExercises = lesson.blocks.count
        isShowingFeedback = false
        feedbackResult = nil
        isLessonComplete = false
        isShowingBadge = false
    }
    
    func loadLessonFromJSON(named fileName: String, lessonId: String) async throws {
        let chapterData = try await LessonLoader.loadChapter(named: fileName)
        guard let lesson = chapterData.chapter.lessons.first(where: { $0.id == lessonId }) else {
            throw LessonError.lessonNotFound(lessonId)
        }
        loadLesson(lesson)
    }
    
    // MARK: - Navigation
    func continueToNextBlock() {
        guard !isOnLastBlock else {
            completeLesson()
            return
        }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            currentBlockIndex += 1
            isShowingFeedback = false
            feedbackResult = nil
        }
    }
    
    func skipTeachingBlock() {
        if currentBlock?.type == .teaching {
            continueToNextBlock()
        }
    }
    
    // MARK: - Answer Submission
    func submitAnswer(_ answer: Any, for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let correctAnswer = content.correctAnswer else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        let isCorrect = correctAnswer.matches(answer)
        let xp = isCorrect ? (block.xp ?? 5) : 0
        
        if isCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: isCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: formatCorrectAnswer(correctAnswer)
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = isCorrect
        
        return result
    }
    
    func submitDragAndDropAnswer(_ answers: [String: String], for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let correctAnswers = content.correctAnswers else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        let isCorrect = answers == correctAnswers
        let xp = isCorrect ? (block.xp ?? 5) : 0
        
        if isCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: isCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: nil
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = isCorrect
        
        return result
    }
    
    func submitOrderAnswer(_ order: [String], for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let correctOrder = content.correctOrder else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        let isCorrect = order == correctOrder
        let xp = isCorrect ? (block.xp ?? 5) : 0
        
        if isCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: isCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: nil
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = isCorrect
        
        return result
    }
    
    func submitMatchPairsAnswer(_ matches: [String: String], for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let pairs = content.pairs else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        let correctMatches = Dictionary(uniqueKeysWithValues: pairs.map { ($0.left, $0.right) })
        let isCorrect = matches == correctMatches
        let xp = isCorrect ? (block.xp ?? 5) : 0
        
        if isCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: isCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: nil
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = isCorrect
        
        return result
    }
    
    func submitFillBlankAnswer(_ answers: [String: String], for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let blanks = content.blanks else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        var allCorrect = true
        for blank in blanks {
            let userAnswer = answers[blank.id]?.lowercased().trimmingCharacters(in: .whitespaces) ?? ""
            let isBlankCorrect = blank.correctAnswers.map { $0.lowercased() }.contains(userAnswer)
            if !isBlankCorrect {
                allCorrect = false
                break
            }
        }
        
        let xp = allCorrect ? (block.xp ?? 5) : 0
        
        if allCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: allCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: blanks.map { $0.correctAnswers.first ?? "" }.joined(separator: ", ")
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = allCorrect
        
        return result
    }
    
    func submitCalculationAnswer(_ answer: Double, for block: LessonBlock) -> AnswerResult {
        guard let content = block.content as BlockContent?,
              let correctAnswer = content.correctAnswer else {
            return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "Erreur de validation", correctAnswer: nil)
        }
        
        let tolerance = Double(content.tolerance ?? 0)
        var isCorrect = false
        
        if case .number(let correct) = correctAnswer {
            isCorrect = abs(answer - correct) <= tolerance
        }
        
        let xp = isCorrect ? (block.xp ?? 5) : 0
        
        if isCorrect {
            sessionState.xpEarned += xp
            sessionState.correctAnswers += 1
        }
        
        let result = AnswerResult(
            isCorrect: isCorrect,
            xpEarned: xp,
            explanation: content.explanation ?? "",
            correctAnswer: formatCorrectAnswer(correctAnswer)
        )
        
        feedbackResult = result
        isShowingFeedback = true
        sessionState.lastAnswerCorrect = isCorrect
        
        return result
    }
    
    // MARK: - Lesson Completion
    private func completeLesson() {
        guard let lesson = currentLesson else { return }
        
        isLessonComplete = true
        
        userProgress.totalXP += sessionState.xpEarned
        userProgress.completedLessons.insert(lesson.id)
        
        if let badge = lesson.badgeUnlocked {
            userProgress.unlockedBadges.append(badge)
            sessionState.earnedBadge = badge
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                    self.isShowingBadge = true
                }
            }
        }
        
        let lessonProgress = LessonProgress(
            lessonId: lesson.id,
            currentBlockIndex: totalBlocks,
            xpEarned: sessionState.xpEarned,
            correctAnswers: sessionState.correctAnswers,
            totalAnswers: exerciseBlocks.count,
            isCompleted: true,
            completedAt: Date()
        )
        userProgress.lessonProgress[lesson.id] = lessonProgress
        
        progressStorage.saveProgress(userProgress)
    }
    
    func dismissBadge() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            isShowingBadge = false
        }
    }
    
    // MARK: - Helpers
    private func formatCorrectAnswer(_ answer: CorrectAnswer) -> String {
        switch answer {
        case .single(let value):
            return value
        case .boolean(let value):
            return value ? "Vrai" : "Faux"
        case .number(let value):
            return String(format: "%.0f", value)
        case .array(let values):
            return values.joined(separator: ", ")
        }
    }
    
    // MARK: - Progress Access
    func getTotalXP() -> Int {
        userProgress.totalXP
    }
    
    func isLessonCompleted(_ lessonId: String) -> Bool {
        userProgress.completedLessons.contains(lessonId)
    }
    
    func getUnlockedBadges() -> [Badge] {
        userProgress.unlockedBadges
    }
}

// MARK: - Errors

enum LessonError: Error, LocalizedError {
    case lessonNotFound(String)
    case chapterNotFound(String)
    case invalidJSON
    case fileNotFound(String)
    
    var errorDescription: String? {
        switch self {
        case .lessonNotFound(let id):
            return "Leçon non trouvée: \(id)"
        case .chapterNotFound(let id):
            return "Chapitre non trouvé: \(id)"
        case .invalidJSON:
            return "Format JSON invalide"
        case .fileNotFound(let name):
            return "Fichier non trouvé: \(name)"
        }
    }
}
