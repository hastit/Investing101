import SwiftUI

// MARK: - Primary Button

struct PrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isEnabled: Bool = true
    var style: PrimaryButtonStyle = .primary
    
    enum PrimaryButtonStyle {
        case primary
        case secondary
        case success
        case error
        
        var backgroundColor: Color {
            switch self {
            case .primary: return Color.trading101.primary
            case .secondary: return Color.trading101.secondary
            case .success: return Color.trading101.success
            case .error: return Color.trading101.error
            }
        }
        
        var shadowColor: Color {
            switch self {
            case .primary: return Color.trading101.primaryDark
            case .secondary: return Color(hex: "1490C6")
            case .success: return Color.trading101.primaryDark
            case .error: return Color(hex: "CC3B3B")
            }
        }
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if let icon = icon {
                    Text(icon)
                        .font(.system(size: 20))
                }
                Text(title)
                    .font(.trading101BodyBold())
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: CornerRadius.large)
                        .fill(style.shadowColor)
                        .offset(y: 4)
                    
                    RoundedRectangle(cornerRadius: CornerRadius.large)
                        .fill(isEnabled ? style.backgroundColor : Color.trading101.textMuted)
                }
            )
        }
        .disabled(!isEnabled)
        .buttonStyle(BounceButtonStyle())
    }
}

// MARK: - Answer Option Button

struct AnswerOptionButton: View {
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
    
    private var textColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return Color.trading101.textPrimary
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Text(option.id.uppercased())
                    .font(.trading101BodyBold())
                    .foregroundColor(borderColor)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .stroke(borderColor, lineWidth: 2)
                    )
                
                Text(option.text)
                    .font(.trading101Body())
                    .foregroundColor(textColor)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if isShowingResult {
                    if let isCorrect = isCorrect {
                        Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(isCorrect ? Color.trading101.success : Color.trading101.error)
                    }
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

// MARK: - True/False Button

struct TrueFalseButton: View {
    let isTrue: Bool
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
        return isSelected ? (isTrue ? Color.trading101.success : Color.trading101.error).opacity(0.2) : Color.trading101.cardBackground
    }
    
    private var borderColor: Color {
        if isShowingResult {
            if let isCorrect = isCorrect {
                return isCorrect ? Color.trading101.success : Color.trading101.error
            }
        }
        return isSelected ? (isTrue ? Color.trading101.success : Color.trading101.error) : Color.trading101.cardBackgroundLight
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: Spacing.sm) {
                Image(systemName: isTrue ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(isTrue ? Color.trading101.success : Color.trading101.error)
                
                Text(isTrue ? "VRAI" : "FAUX")
                    .font(.trading101BodyBold())
                    .foregroundColor(Color.trading101.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .fill(backgroundColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CornerRadius.large)
                    .stroke(borderColor, lineWidth: 2)
            )
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isShowingResult)
    }
}

// MARK: - Bounce Button Style

struct BounceButtonStyle: SwiftUI.ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Continue Button

struct ContinueButton: View {
    let action: () -> Void
    var title: String = "CONTINUER"
    
    var body: some View {
        PrimaryButton(title: title, icon: nil, action: action)
    }
}

// MARK: - Close Button

struct CloseButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color.trading101.textSecondary)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(Color.trading101.cardBackground)
                )
        }
    }
}

// MARK: - Previews

#Preview("Primary Button") {
    VStack(spacing: 20) {
        PrimaryButton(title: "CONTINUER", icon: nil, action: {})
        PrimaryButton(title: "Vérifier", icon: "✓", action: {}, style: .success)
        PrimaryButton(title: "Réessayer", icon: nil, action: {}, style: .error)
    }
    .padding()
    .background(Color.trading101.background)
}
