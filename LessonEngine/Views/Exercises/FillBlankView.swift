import SwiftUI

struct FillBlankView: View {
    let block: LessonBlock
    let onAnswer: ([String: String]) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var answers: [String: String] = [:]
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @FocusState private var focusedBlank: String?
    
    private var content: BlockContent {
        block.content
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    private var blanks: [BlankItem] {
        content.blanks ?? []
    }
    
    private var parsedQuestion: [QuestionPart] {
        parseQuestion(question)
    }
    
    var body: some View {
        QuestionCard(question: "Complète les espaces vides :") {
            VStack(spacing: Spacing.lg) {
                FlowLayout(spacing: Spacing.sm) {
                    ForEach(Array(parsedQuestion.enumerated()), id: \.offset) { index, part in
                        switch part {
                        case .text(let text):
                            Text(text)
                                .font(.trading101Body())
                                .foregroundColor(Color.trading101.textPrimary)
                        case .blank(let blankId):
                            BlankTextField(
                                text: Binding(
                                    get: { answers[blankId] ?? "" },
                                    set: { answers[blankId] = $0 }
                                ),
                                isCorrect: getBlankCorrectness(blankId),
                                isShowingResult: isShowingFeedback
                            )
                            .focused($focusedBlank, equals: blankId)
                        }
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
                        isEnabled: allBlanksHaveAnswers
                    )
                }
            }
        }
        .onAppear {
            for blank in blanks {
                answers[blank.id] = ""
            }
        }
    }
    
    private var allBlanksHaveAnswers: Bool {
        blanks.allSatisfy { blank in
            let answer = answers[blank.id] ?? ""
            return !answer.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }
    
    private func parseQuestion(_ question: String) -> [QuestionPart] {
        var parts: [QuestionPart] = []
        var currentText = ""
        var blankIndex = 0
        
        var i = question.startIndex
        while i < question.endIndex {
            if question[i] == "_" {
                var underscoreCount = 0
                var j = i
                while j < question.endIndex && question[j] == "_" {
                    underscoreCount += 1
                    j = question.index(after: j)
                }
                
                if underscoreCount >= 3 {
                    if !currentText.isEmpty {
                        parts.append(.text(currentText))
                        currentText = ""
                    }
                    
                    if blankIndex < blanks.count {
                        parts.append(.blank(blanks[blankIndex].id))
                        blankIndex += 1
                    }
                    i = j
                    continue
                }
            }
            
            currentText.append(question[i])
            i = question.index(after: i)
        }
        
        if !currentText.isEmpty {
            parts.append(.text(currentText))
        }
        
        return parts
    }
    
    private func getBlankCorrectness(_ blankId: String) -> Bool? {
        guard isShowingFeedback else { return nil }
        
        guard let blank = blanks.first(where: { $0.id == blankId }),
              let userAnswer = answers[blankId]?.lowercased().trimmingCharacters(in: .whitespaces) else {
            return nil
        }
        
        let correctAnswers = blank.correctAnswers.map { $0.lowercased() }
        return correctAnswers.contains(userAnswer)
    }
    
    private func submitAnswer() {
        focusedBlank = nil
        let answerResult = onAnswer(answers)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
}

// MARK: - Question Part

enum QuestionPart {
    case text(String)
    case blank(String)
}

// MARK: - Blank Text Field

struct BlankTextField: View {
    @Binding var text: String
    let isCorrect: Bool?
    let isShowingResult: Bool
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return Color.trading101.secondary
    }
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.2) : Color.trading101.error.opacity(0.2)
            }
        }
        return Color.trading101.cardBackground
    }
    
    var body: some View {
        TextField("", text: $text)
            .font(.trading101BodyBold())
            .foregroundColor(Color.trading101.textPrimary)
            .multilineTextAlignment(.center)
            .frame(width: 120, height: 40)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.small)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.small)
                    .stroke(borderColor, lineWidth: 2)
            )
            .disabled(isShowingResult)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxX: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            positions.append(CGPoint(x: currentX, y: currentY))
            
            currentX += size.width + spacing
            maxX = max(maxX, currentX)
            lineHeight = max(lineHeight, size.height)
        }
        
        return (CGSize(width: maxX, height: currentY + lineHeight), positions)
    }
}

#Preview {
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .fillBlank,
        xp: 6,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Plus une entreprise fait de _____, plus elle prend de la _____.",
            options: nil,
            correctAnswer: nil,
            explanation: "Profit et valeur sont liés.",
            items: nil,
            categories: nil,
            correctAnswers: nil,
            pairs: nil,
            blanks: [
                BlankItem(id: "blank1", correctAnswers: ["profit", "profits", "bénéfices"], position: 0),
                BlankItem(id: "blank2", correctAnswers: ["valeur"], position: 1)
            ],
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
    
    return FillBlankView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 6, explanation: "Parfait!", correctAnswer: "profit, valeur") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
