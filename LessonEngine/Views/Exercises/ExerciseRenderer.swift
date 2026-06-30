import SwiftUI

struct ExerciseRenderer: View {
    let block: LessonBlock
    @ObservedObject var engine: LessonEngine
    let onContinue: () -> Void
    
    var body: some View {
        Group {
            switch block.exerciseType {
            case .multipleChoice:
                MultipleChoiceView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .trueFalse:
                TrueFalseView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .dragAndDrop:
                DragAndDropView(
                    block: block,
                    onAnswer: { answers in
                        engine.submitDragAndDropAnswer(answers, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .matchPairs:
                MatchPairsView(
                    block: block,
                    onAnswer: { matches in
                        engine.submitMatchPairsAnswer(matches, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .fillBlank:
                FillBlankView(
                    block: block,
                    onAnswer: { answers in
                        engine.submitFillBlankAnswer(answers, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .orderSteps:
                OrderStepsView(
                    block: block,
                    onAnswer: { order in
                        engine.submitOrderAnswer(order, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .scenarioDecision:
                ScenarioDecisionView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .miniCalculation:
                MiniCalculationView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitCalculationAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .portfolioBuilding:
                PortfolioBuildingView(
                    block: block,
                    onComplete: { _ in },
                    onContinue: onContinue
                )
                
            case .flashcards:
                FlashcardView(
                    block: block,
                    onComplete: onContinue
                )
                
            case .imageQuestion:
                ImageQuestionView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .tapCorrectGraph:
                TapCorrectGraphView(
                    block: block,
                    onAnswer: { answer in
                        engine.submitAnswer(answer, for: block)
                    },
                    onContinue: onContinue
                )
                
            case .identifyMistakes:
                IdentifyMistakesView(
                    block: block,
                    onAnswer: { mistakes in
                        if let correctAnswer = block.content.correctAnswer,
                           case .array(let correctMistakes) = correctAnswer {
                            let isCorrect = Set(mistakes) == Set(correctMistakes)
                            let xp = isCorrect ? (block.xp ?? 5) : 0
                            return AnswerResult(
                                isCorrect: isCorrect,
                                xpEarned: xp,
                                explanation: block.content.explanation ?? "",
                                correctAnswer: nil
                            )
                        }
                        return AnswerResult(isCorrect: false, xpEarned: 0, explanation: "", correctAnswer: nil)
                    },
                    onContinue: onContinue
                )
                
            case .none:
                Text("Type d'exercice non supporté")
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.error)
            }
        }
    }
}

// MARK: - Block Renderer

struct BlockRenderer: View {
    let block: LessonBlock
    @ObservedObject var engine: LessonEngine
    let onContinue: () -> Void
    
    var body: some View {
        switch block.type {
        case .teaching:
            TeachingCard(
                title: block.content.title,
                text: block.content.text ?? "",
                onContinue: onContinue
            )
            
        case .exercise:
            ExerciseRenderer(
                block: block,
                engine: engine,
                onContinue: onContinue
            )
        }
    }
}

#Preview {
    let engine = LessonEngine()
    
    let block = LessonBlock(
        id: "test",
        type: .exercise,
        exerciseType: .multipleChoice,
        xp: 5,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Test question?",
            options: [
                AnswerOption(id: "a", text: "Option A"),
                AnswerOption(id: "b", text: "Option B")
            ],
            correctAnswer: .single("a"),
            explanation: "A is correct!",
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
    
    return ExerciseRenderer(block: block, engine: engine, onContinue: {})
        .background(Color.trading101.background)
}
