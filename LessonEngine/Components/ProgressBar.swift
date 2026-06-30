import SwiftUI

// MARK: - Lesson Progress Bar

struct LessonProgressBar: View {
    let progress: Double
    let xpEarned: Int
    let onClose: () -> Void
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            CloseButton(action: onClose)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: CornerRadius.pill)
                        .fill(Color.trading101.cardBackground)
                        .frame(height: 16)
                    
                    RoundedRectangle(cornerRadius: CornerRadius.pill)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.trading101.primary, Color.trading101.success]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geometry.size.width * animatedProgress), height: 16)
                }
            }
            .frame(height: 16)
            
            XPCounter(xp: xpEarned)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animatedProgress = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                animatedProgress = newValue
            }
        }
    }
}

// MARK: - XP Counter

struct XPCounter: View {
    let xp: Int
    
    @State private var displayedXP: Int = 0
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 14))
                .foregroundColor(Color.trading101.xpGold)
            
            Text("\(displayedXP)")
                .font(.trading101BodyBold())
                .foregroundColor(Color.trading101.xpGold)
                .contentTransition(.numericText())
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .background(
            Capsule()
                .fill(Color.trading101.xpGold.opacity(0.2))
        )
        .scaleEffect(isAnimating ? 1.2 : 1.0)
        .onAppear {
            displayedXP = xp
        }
        .onChange(of: xp) { oldValue, newValue in
            if newValue > oldValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    isAnimating = true
                }
                withAnimation(.linear(duration: 0.3)) {
                    displayedXP = newValue
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        isAnimating = false
                    }
                }
            } else {
                displayedXP = newValue
            }
        }
    }
}

// MARK: - Circular Progress

struct CircularProgress: View {
    let progress: Double
    let lineWidth: CGFloat
    let size: CGFloat
    
    init(progress: Double, lineWidth: CGFloat = 8, size: CGFloat = 100) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.size = size
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.trading101.cardBackground, lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.trading101.primary, Color.trading101.success]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Preview

#Preview("Progress Bar") {
    VStack(spacing: 40) {
        LessonProgressBar(progress: 0.3, xpEarned: 15, onClose: {})
        LessonProgressBar(progress: 0.7, xpEarned: 45, onClose: {})
        LessonProgressBar(progress: 1.0, xpEarned: 100, onClose: {})
        
        CircularProgress(progress: 0.75)
    }
    .padding()
    .background(Color.trading101.background)
}
