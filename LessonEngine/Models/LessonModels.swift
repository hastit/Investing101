import Foundation

// MARK: - Main Lesson Structure

struct LessonData: Codable, Identifiable {
    let id: String
    let title: String
    let xpReward: Int
    let estimatedDuration: String
    let badgeUnlocked: Badge?
    let prerequisites: [String]
    let blocks: [LessonBlock]
    let finalQuiz: FinalQuiz?
    let completion: LessonCompletion
}

struct LessonBlock: Codable, Identifiable {
    let id: String
    let type: BlockType
    let exerciseType: ExerciseType?
    let xp: Int?
    let content: BlockContent
    
    enum BlockType: String, Codable {
        case teaching
        case exercise
    }
}

struct BlockContent: Codable {
    // Teaching content
    let title: String?
    let text: String?
    
    // Exercise content
    let question: String?
    let options: [AnswerOption]?
    let correctAnswer: CorrectAnswer?
    let explanation: String?
    
    // Drag and drop
    let items: [DragItem]?
    let categories: [Category]?
    let correctAnswers: [String: String]?
    
    // Match pairs
    let pairs: [MatchPair]?
    
    // Fill in blank
    let blanks: [BlankItem]?
    
    // Order steps
    let correctOrder: [String]?
    
    // Scenario
    let scenario: String?
    
    // Mini calculation
    let inputType: String?
    let tolerance: Int?
    let unit: String?
    let hint: String?
    
    // Portfolio builder
    let budget: Double?
    let availableAssets: [PortfolioAsset]?
    let feedbackRules: [FeedbackRule]?
    
    // Image question
    let imageUrl: String?
    let imagePlaceholder: String?
    
    init(
        title: String? = nil,
        text: String? = nil,
        question: String? = nil,
        options: [AnswerOption]? = nil,
        correctAnswer: CorrectAnswer? = nil,
        explanation: String? = nil,
        items: [DragItem]? = nil,
        categories: [Category]? = nil,
        correctAnswers: [String: String]? = nil,
        pairs: [MatchPair]? = nil,
        blanks: [BlankItem]? = nil,
        correctOrder: [String]? = nil,
        scenario: String? = nil,
        inputType: String? = nil,
        tolerance: Int? = nil,
        unit: String? = nil,
        hint: String? = nil,
        budget: Double? = nil,
        availableAssets: [PortfolioAsset]? = nil,
        feedbackRules: [FeedbackRule]? = nil,
        imageUrl: String? = nil,
        imagePlaceholder: String? = nil
    ) {
        self.title = title
        self.text = text
        self.question = question
        self.options = options
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.items = items
        self.categories = categories
        self.correctAnswers = correctAnswers
        self.pairs = pairs
        self.blanks = blanks
        self.correctOrder = correctOrder
        self.scenario = scenario
        self.inputType = inputType
        self.tolerance = tolerance
        self.unit = unit
        self.hint = hint
        self.budget = budget
        self.availableAssets = availableAssets
        self.feedbackRules = feedbackRules
        self.imageUrl = imageUrl
        self.imagePlaceholder = imagePlaceholder
    }
}

// MARK: - Exercise Types

enum ExerciseType: String, Codable {
    case multipleChoice = "multiple_choice"
    case trueFalse = "true_false"
    case dragAndDrop = "drag_and_drop"
    case matchPairs = "match_pairs"
    case fillBlank = "fill_blank"
    case orderSteps = "order_steps"
    case scenarioDecision = "scenario_decision"
    case miniCalculation = "mini_calculation"
    case portfolioBuilding = "portfolio_building"
    case flashcards = "flashcards"
    case imageQuestion = "image_question"
    case identifyMistakes = "identify_mistakes"
    case tapCorrectGraph = "tap_correct_graph"
}

// MARK: - Supporting Types

struct AnswerOption: Codable, Identifiable, Hashable {
    let id: String
    let text: String
    let imageUrl: String?
    
    init(id: String, text: String, imageUrl: String? = nil) {
        self.id = id
        self.text = text
        self.imageUrl = imageUrl
    }
}

enum CorrectAnswer: Codable {
    case single(String)
    case boolean(Bool)
    case number(Double)
    case array([String])
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let stringValue = try? container.decode(String.self) {
            self = .single(stringValue)
            return
        }
        
        if let boolValue = try? container.decode(Bool.self) {
            self = .boolean(boolValue)
            return
        }
        
        if let numberValue = try? container.decode(Double.self) {
            self = .number(numberValue)
            return
        }
        
        if let arrayValue = try? container.decode([String].self) {
            self = .array(arrayValue)
            return
        }
        
        throw DecodingError.typeMismatch(
            CorrectAnswer.self,
            DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Could not decode CorrectAnswer")
        )
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .single(let value):
            try container.encode(value)
        case .boolean(let value):
            try container.encode(value)
        case .number(let value):
            try container.encode(value)
        case .array(let value):
            try container.encode(value)
        }
    }
    
    func matches(_ answer: Any) -> Bool {
        switch self {
        case .single(let correct):
            return (answer as? String)?.lowercased() == correct.lowercased()
        case .boolean(let correct):
            return (answer as? Bool) == correct
        case .number(let correct):
            if let num = answer as? Double {
                return abs(num - correct) < 0.01
            }
            return false
        case .array(let correct):
            if let arr = answer as? [String] {
                return arr == correct
            }
            return false
        }
    }
}

struct DragItem: Codable, Identifiable, Hashable {
    let id: String
    let text: String
    let imageUrl: String?
    
    init(id: String, text: String, imageUrl: String? = nil) {
        self.id = id
        self.text = text
        self.imageUrl = imageUrl
    }
}

struct Category: Codable, Identifiable {
    let id: String
    let name: String
}

struct MatchPair: Codable, Identifiable {
    var id: String { left + right }
    let left: String
    let right: String
}

struct BlankItem: Codable, Identifiable {
    let id: String
    let correctAnswers: [String]
    let position: Int
}

struct PortfolioAsset: Codable, Identifiable {
    let id: String
    let name: String
    let type: String
    let price: Double?
    let description: String?
}

struct FeedbackRule: Codable {
    let condition: String
    let strengths: [String]
    let weaknesses: [String]
    let profile: String
}

// MARK: - Quiz & Completion

struct FinalQuiz: Codable {
    let id: String
    let title: String
    let questions: [QuizQuestion]
}

struct QuizQuestion: Codable, Identifiable {
    let id: String
    let type: ExerciseType
    let question: String
    let options: [AnswerOption]?
    let items: [DragItem]?
    let correctAnswer: CorrectAnswer?
    let correctOrder: [String]?
    let explanation: String
}

struct LessonCompletion: Codable {
    let message: String
    let xpEarned: Int
    let totalChapterXP: Int?
    let badgeEarned: Badge?
    let chapterComplete: Bool?
    let nextLesson: String?
    let nextChapter: String?
}

struct Badge: Codable, Identifiable {
    let id: String
    let name: String
    let icon: String
    let description: String?
}

// MARK: - Chapter Structure

struct ChapterData: Codable {
    let chapter: ChapterInfo
    let chapterSummary: ChapterSummary?
}

struct ChapterInfo: Codable, Identifiable {
    let id: String
    let title: String
    let icon: String
    let color: String
    let totalXP: Int
    let estimatedDuration: String
    let chapterBadge: Badge
    let lessons: [LessonData]
}

struct ChapterSummary: Codable {
    let totalBlocks: Int
    let totalExercises: Int
    let totalTeachingBlocks: Int
    let exerciseBreakdown: [String: Int]
    let xpBreakdown: [String: Int]
}
