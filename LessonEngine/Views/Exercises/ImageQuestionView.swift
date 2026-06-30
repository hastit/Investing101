import SwiftUI

struct ImageQuestionView: View {
    let block: LessonBlock
    let onAnswer: (String) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedOption: String?
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    @State private var shakeWrongAnswer = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var options: [AnswerOption] {
        content.options ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    private var imageUrl: String? {
        content.imageUrl
    }
    
    private var imagePlaceholder: String? {
        content.imagePlaceholder
    }
    
    var body: some View {
        QuestionCard(question: question) {
            VStack(spacing: Spacing.lg) {
                ImagePlaceholderView(
                    imageUrl: imageUrl,
                    placeholder: imagePlaceholder
                )
                
                VStack(spacing: Spacing.md) {
                    ForEach(options) { option in
                        ImageOptionButton(
                            option: option,
                            isSelected: selectedOption == option.id,
                            isCorrect: getOptionCorrectness(option.id),
                            isShowingResult: isShowingFeedback,
                            action: { selectOption(option.id) }
                        )
                        .shake(trigger: shakeWrongAnswer && selectedOption == option.id && result?.isCorrect == false)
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
                        isEnabled: selectedOption != nil
                    )
                }
            }
        }
    }
    
    private func selectOption(_ optionId: String) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedOption = optionId
        }
    }
    
    private func submitAnswer() {
        guard let selected = selectedOption else { return }
        
        let answerResult = onAnswer(selected)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
        
        if !answerResult.isCorrect {
            shakeWrongAnswer = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                shakeWrongAnswer = false
            }
        }
    }
    
    private func getOptionCorrectness(_ optionId: String) -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .single(let correct) = correctAnswer {
            if optionId == correct {
                return true
            }
            if optionId == selectedOption && optionId != correct {
                return false
            }
        }
        return nil
    }
}

// MARK: - Image Placeholder View

struct ImagePlaceholderView: View {
    let imageUrl: String?
    let placeholder: String?
    
    var body: some View {
        ZStack {
            if let url = imageUrl, let imageURL = URL(string: url) {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .tint(Color.trading101.secondary)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        PlaceholderContent(text: placeholder ?? "Image")
                    @unknown default:
                        PlaceholderContent(text: placeholder ?? "Image")
                    }
                }
            } else {
                PlaceholderContent(text: placeholder ?? "📊 Graphique")
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 180)
        .background(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .fill(Color.trading101.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CornerRadius.large)
                .stroke(Color.trading101.cardBackgroundLight, lineWidth: 1)
        )
    }
}

struct PlaceholderContent: View {
    let text: String
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            Text(text)
                .font(.system(size: 48))
            Text("[Image placeholder]")
                .font(.trading101Caption())
                .foregroundColor(Color.trading101.textMuted)
        }
    }
}

// MARK: - Image Option Button

struct ImageOptionButton: View {
    let option: AnswerOption
    let isSelected: Bool
    let isCorrect: Bool?
    let isShowingResult: Bool
    let action: () -> Void
    
    private var backgroundColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success.opacity(0.2) : Color.trading101.error.opacity(0.2)
            }
        }
        return isSelected ? Color.trading101.secondary.opacity(0.2) : Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return isSelected ? Color.trading101.secondary : Color.trading101.cardBackgroundLight
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                if let imageUrl = option.imageUrl {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } placeholder: {
                        Color.trading101.cardBackgroundLight
                    }
                    .frame(width: 60, height: 40)
                    .cornerRadius(CornerRadius.small)
                }
                
                Text(option.text)
                    .font(.trading101Body())
                    .foregroundColor(Color.trading101.textPrimary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if isShowingResult {
                    if let isCorrect = isCorrect {
                        Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
                    }
                } else if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color.trading101.secondary)
                }
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.medium)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isShowingResult)
    }
}

// MARK: - Tap Correct Graph View

struct TapCorrectGraphView: View {
    let block: LessonBlock
    let onAnswer: (String) -> AnswerResult
    let onContinue: () -> Void
    
    @State private var selectedOption: String?
    @State private var result: AnswerResult?
    @State private var isShowingFeedback = false
    
    private var content: BlockContent {
        block.content
    }
    
    private var options: [AnswerOption] {
        content.options ?? []
    }
    
    private var question: String {
        content.question ?? ""
    }
    
    var body: some View {
        QuestionCard(question: question, scenario: content.scenario) {
            VStack(spacing: Spacing.lg) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.md) {
                    ForEach(options) { option in
                        GraphOptionCard(
                            option: option,
                            isSelected: selectedOption == option.id,
                            isCorrect: getOptionCorrectness(option.id),
                            isShowingResult: isShowingFeedback,
                            action: { selectOption(option.id) }
                        )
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
                        isEnabled: selectedOption != nil
                    )
                }
            }
        }
    }
    
    private func selectOption(_ optionId: String) {
        guard !isShowingFeedback else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            selectedOption = optionId
        }
    }
    
    private func submitAnswer() {
        guard let selected = selectedOption else { return }
        
        let answerResult = onAnswer(selected)
        result = answerResult
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isShowingFeedback = true
        }
    }
    
    private func getOptionCorrectness(_ optionId: String) -> Bool? {
        guard isShowingFeedback else { return nil }
        
        if let correctAnswer = content.correctAnswer,
           case .single(let correct) = correctAnswer {
            if optionId == correct {
                return true
            }
            if optionId == selectedOption && optionId != correct {
                return false
            }
        }
        return nil
    }
}

struct GraphOptionCard: View {
    let option: AnswerOption
    let isSelected: Bool
    let isCorrect: Bool?
    let isShowingResult: Bool
    let action: () -> Void
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return isSelected ? Color.trading101.secondary : Color.trading101.cardBackgroundLight
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.medium)
                        .fill(Color.trading101.cardBackgroundLight)
                    
                    Text("📈")
                        .font(.system(size: 32))
                }
                .frame(height: 80)
                
                Text(option.text)
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(Color.trading101.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .stroke(borderColor, lineWidth: isSelected ? 3 : 1)
            )
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isShowingResult)
    }
}

#Preview("Image Question") {
    let block = LessonBlock(
        id: "image_test",
        type: .exercise,
        exerciseType: .imageQuestion,
        xp: 5,
        content: BlockContent(
            title: nil,
            text: nil,
            question: "Quel graphique montre une croissance composée ?",
            options: [
                AnswerOption(id: "a", text: "Graphique A (linéaire)"),
                AnswerOption(id: "b", text: "Graphique B (exponentiel)"),
                AnswerOption(id: "c", text: "Graphique C (décroissant)")
            ],
            correctAnswer: .single("b"),
            explanation: "La croissance composée crée une courbe exponentielle.",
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
            imagePlaceholder: "📊 Graphiques"
        )
    )
    
    return ImageQuestionView(
        block: block,
        onAnswer: { _ in AnswerResult(isCorrect: true, xpEarned: 5, explanation: "Correct!", correctAnswer: "b") },
        onContinue: {}
    )
    .background(Color.trading101.background)
}
