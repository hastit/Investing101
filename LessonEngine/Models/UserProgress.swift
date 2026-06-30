import Foundation

// MARK: - User Progress Tracking

struct UserProgress: Codable {
    var totalXP: Int
    var currentStreak: Int
    var completedLessons: Set<String>
    var completedChapters: Set<String>
    var unlockedBadges: [Badge]
    var lessonProgress: [String: LessonProgress]
    
    init() {
        self.totalXP = 0
        self.currentStreak = 0
        self.completedLessons = []
        self.completedChapters = []
        self.unlockedBadges = []
        self.lessonProgress = [:]
    }
}

struct LessonProgress: Codable {
    var lessonId: String
    var currentBlockIndex: Int
    var xpEarned: Int
    var correctAnswers: Int
    var totalAnswers: Int
    var isCompleted: Bool
    var completedAt: Date?
    
    var accuracy: Double {
        guard totalAnswers > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalAnswers)
    }
}

// MARK: - Session State

struct LessonSessionState {
    var currentBlockIndex: Int = 0
    var xpEarned: Int = 0
    var correctAnswers: Int = 0
    var totalExercises: Int = 0
    var answers: [String: Any] = [:]
    var isShowingFeedback: Bool = false
    var lastAnswerCorrect: Bool = false
    var isLessonComplete: Bool = false
    var earnedBadge: Badge? = nil
    
    var progress: Double {
        guard totalExercises > 0 else { return 0 }
        return Double(currentBlockIndex) / Double(totalExercises)
    }
}

// MARK: - Answer Result

struct AnswerResult {
    let isCorrect: Bool
    let xpEarned: Int
    let explanation: String
    let correctAnswer: String?
}
