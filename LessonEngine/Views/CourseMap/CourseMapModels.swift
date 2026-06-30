import Foundation
import SwiftUI

// MARK: - Course Map Data Manager

@MainActor
class CourseMapManager: ObservableObject {
    @Published var chapters: [ChapterData] = []
    @Published var userProgress: UserProgress
    @Published var isLoading = true
    @Published var currentStreak: Int = 0
    
    private let progressStorage: ProgressStorage
    
    var totalXP: Int {
        userProgress.totalXP
    }
    
    var completedLessonsCount: Int {
        userProgress.completedLessons.count
    }
    
    var totalLessonsCount: Int {
        chapters.reduce(0) { $0 + $1.chapter.lessons.count }
    }
    
    var moduleProgress: Double {
        guard totalLessonsCount > 0 else { return 0 }
        return Double(completedLessonsCount) / Double(totalLessonsCount)
    }
    
    init(progressStorage: ProgressStorage = .shared) {
        self.progressStorage = progressStorage
        self.userProgress = progressStorage.loadProgress()
        self.currentStreak = userProgress.currentStreak
    }
    
    func loadCourseData() async {
        isLoading = true
        
        if let url = Bundle.main.url(forResource: "Chapter1_Content", withExtension: "json") {
            do {
                let data = try Data(contentsOf: url)
                let chapter = try JSONDecoder().decode(ChapterData.self, from: data)
                await MainActor.run {
                    self.chapters = [chapter]
                    self.isLoading = false
                }
            } catch {
                print("Failed to load course data: \(error)")
                await MainActor.run {
                    self.isLoading = false
                }
            }
        } else {
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    func isLessonCompleted(_ lessonId: String) -> Bool {
        userProgress.completedLessons.contains(lessonId)
    }
    
    func isLessonUnlocked(_ lesson: LessonData) -> Bool {
        if lesson.prerequisites.isEmpty {
            return true
        }
        return lesson.prerequisites.allSatisfy { userProgress.completedLessons.contains($0) }
    }
    
    func getLessonState(_ lesson: LessonData) -> LessonNodeState {
        if isLessonCompleted(lesson.id) {
            return .completed
        } else if isLessonUnlocked(lesson) {
            return .current
        } else {
            return .locked
        }
    }
    
    func completeLesson(_ lesson: LessonData, xpEarned: Int) {
        userProgress.completedLessons.insert(lesson.id)
        userProgress.totalXP += xpEarned
        
        if let badge = lesson.badgeUnlocked {
            userProgress.unlockedBadges.append(badge)
        }
        
        progressStorage.saveProgress(userProgress)
        objectWillChange.send()
    }
    
    func getCurrentLesson() -> LessonData? {
        for chapter in chapters {
            for lesson in chapter.chapter.lessons {
                if getLessonState(lesson) == .current {
                    return lesson
                }
            }
        }
        return nil
    }
    
    func getChapterProgress(_ chapter: ChapterInfo) -> Double {
        let completedInChapter = chapter.lessons.filter { isLessonCompleted($0.id) }.count
        return Double(completedInChapter) / Double(chapter.lessons.count)
    }
    
    func isChapterCompleted(_ chapter: ChapterInfo) -> Bool {
        chapter.lessons.allSatisfy { isLessonCompleted($0.id) }
    }
}

// MARK: - Lesson Node State

enum LessonNodeState {
    case completed
    case current
    case locked
    
    var color: Color {
        switch self {
        case .completed: return Color.trading101.success
        case .current: return Color.trading101.secondary
        case .locked: return Color.trading101.textMuted
        }
    }
    
    var iconName: String {
        switch self {
        case .completed: return "checkmark"
        case .current: return "play.fill"
        case .locked: return "lock.fill"
        }
    }
}

// MARK: - Map Layout Helper

struct CourseMapLayout {
    static let nodeSize: CGFloat = 70
    static let smallNodeSize: CGFloat = 56
    static let chapterNodeSize: CGFloat = 90
    static let verticalSpacing: CGFloat = 100
    static let horizontalOffset: CGFloat = 60
    
    static func getHorizontalOffset(for index: Int, totalInGroup: Int) -> CGFloat {
        let pattern: [CGFloat] = [0, 1, 0.5, -0.5, -1, 0]
        let patternIndex = index % pattern.count
        return pattern[patternIndex] * horizontalOffset
    }
    
    static func getPathControlPoints(from start: CGPoint, to end: CGPoint) -> (control1: CGPoint, control2: CGPoint) {
        let midY = (start.y + end.y) / 2
        let control1 = CGPoint(x: start.x, y: midY)
        let control2 = CGPoint(x: end.x, y: midY)
        return (control1, control2)
    }
}
