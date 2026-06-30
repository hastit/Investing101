import Foundation

// MARK: - Lesson Loader

struct LessonLoader {
    
    static func loadChapter(named fileName: String) async throws -> ChapterData {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw LessonError.fileNotFound(fileName)
        }
        
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        
        do {
            let chapterData = try decoder.decode(ChapterData.self, from: data)
            return chapterData
        } catch {
            print("JSON Decoding Error: \(error)")
            throw LessonError.invalidJSON
        }
    }
    
    static func loadChapterFromData(_ data: Data) throws -> ChapterData {
        let decoder = JSONDecoder()
        return try decoder.decode(ChapterData.self, from: data)
    }
    
    static func loadLesson(from chapter: ChapterData, lessonId: String) throws -> LessonData {
        guard let lesson = chapter.chapter.lessons.first(where: { $0.id == lessonId }) else {
            throw LessonError.lessonNotFound(lessonId)
        }
        return lesson
    }
    
    static func loadAllChapters() async throws -> [ChapterData] {
        var chapters: [ChapterData] = []
        
        let chapterFiles = [
            "Chapter1_Content",
            "Chapter2_Content",
            "Chapter3_Content"
        ]
        
        for fileName in chapterFiles {
            if let url = Bundle.main.url(forResource: fileName, withExtension: "json") {
                do {
                    let data = try Data(contentsOf: url)
                    let chapter = try loadChapterFromData(data)
                    chapters.append(chapter)
                } catch {
                    print("Failed to load chapter \(fileName): \(error)")
                }
            }
        }
        
        return chapters
    }
}

// MARK: - Progress Storage

class ProgressStorage {
    static let shared = ProgressStorage()
    
    private let userDefaultsKey = "trading101_user_progress"
    
    func saveProgress(_ progress: UserProgress) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(progress)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Failed to save progress: \(error)")
        }
    }
    
    func loadProgress() -> UserProgress {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            return UserProgress()
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(UserProgress.self, from: data)
        } catch {
            print("Failed to load progress: \(error)")
            return UserProgress()
        }
    }
    
    func resetProgress() {
        UserDefaults.standard.removeObject(forKey: userDefaultsKey)
    }
}
