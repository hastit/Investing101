import SwiftUI
import UIKit

// MARK: - Lesson Node View

struct LessonNodeView: View {
    let lesson: LessonData
    let state: LessonNodeState
    let index: Int
    let onTap: () -> Void
    
    @State private var isPulsing = false
    @State private var isPressed = false
    
    private var nodeSize: CGFloat {
        CourseMapLayout.nodeSize
    }
    
    var body: some View {
        Button(action: {
            if state != .locked {
                triggerHaptic()
                onTap()
            }
        }) {
            ZStack {
                // Outer glow for current lesson
                if state == .current {
                    Circle()
                        .fill(state.color.opacity(0.3))
                        .frame(width: nodeSize + 20, height: nodeSize + 20)
                        .scaleEffect(isPulsing ? 1.15 : 1.0)
                }
                
                // Main circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                state.color,
                                state.color.opacity(0.8)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: nodeSize, height: nodeSize)
                    .shadow(color: state.color.opacity(0.4), radius: state == .current ? 12 : 6, y: 4)
                
                // Inner highlight
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.3), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                    .frame(width: nodeSize - 8, height: nodeSize - 8)
                    .offset(x: -4, y: -4)
                
                // Icon
                Image(systemName: state.iconName)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                // Lesson number badge
                if state != .locked {
                    Text("\(index + 1)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundColor(state.color)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(Color.white))
                        .offset(x: nodeSize / 2 - 8, y: -nodeSize / 2 + 8)
                }
                
                // XP badge for completed
                if state == .completed {
                    HStack(spacing: 2) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 10))
                        Text("\(lesson.xpReward)")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(Color.trading101.xpGold)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color.trading101.xpGold.opacity(0.2))
                    )
                    .offset(y: nodeSize / 2 + 12)
                }
            }
        }
        .buttonStyle(NodeButtonStyle(isLocked: state == .locked))
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onAppear {
            if state == .current {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
        }
        .onChange(of: state) { _, newState in
            if newState == .current {
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            } else {
                isPulsing = false
            }
        }
    }
    
    private func triggerHaptic() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
}

// MARK: - Chapter Node View

struct ChapterNodeView: View {
    let chapter: ChapterInfo
    let isCompleted: Bool
    let progress: Double
    
    private var nodeSize: CGFloat {
        CourseMapLayout.chapterNodeSize
    }
    
    var body: some View {
        ZStack {
            // Progress ring
            Circle()
                .stroke(Color.trading101.cardBackgroundLight, lineWidth: 6)
                .frame(width: nodeSize + 16, height: nodeSize + 16)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    isCompleted ? Color.trading101.success : Color.trading101.secondary,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .frame(width: nodeSize + 16, height: nodeSize + 16)
                .rotationEffect(.degrees(-90))
            
            // Main circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            isCompleted ? Color.trading101.success : Color.trading101.secondary,
                            isCompleted ? Color.trading101.success.opacity(0.8) : Color.trading101.secondary.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: nodeSize, height: nodeSize)
                .shadow(color: (isCompleted ? Color.trading101.success : Color.trading101.secondary).opacity(0.4), radius: 10, y: 4)
            
            // Icon or badge
            if isCompleted {
                Image(systemName: "crown.fill")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            } else {
                Text(chapter.icon)
                    .font(.system(size: 36))
            }
        }
    }
}

// MARK: - Node Button Style

struct NodeButtonStyle: ButtonStyle {
    let isLocked: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !isLocked ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Path Connector View

struct PathConnectorView: View {
    let startOffset: CGFloat
    let endOffset: CGFloat
    let state: LessonNodeState
    let nextState: LessonNodeState
    
    var body: some View {
        GeometryReader { geometry in
            let startX = geometry.size.width / 2 + startOffset
            let endX = geometry.size.width / 2 + endOffset
            let height = geometry.size.height
            
            Path { path in
                path.move(to: CGPoint(x: startX, y: 0))
                
                let controlY = height / 2
                path.addCurve(
                    to: CGPoint(x: endX, y: height),
                    control1: CGPoint(x: startX, y: controlY),
                    control2: CGPoint(x: endX, y: controlY)
                )
            }
            .stroke(
                LinearGradient(
                    colors: [state.color, nextState.color],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                style: StrokeStyle(lineWidth: 8, lineCap: .round)
            )
            .shadow(color: state.color.opacity(0.3), radius: 4, y: 2)
        }
    }
}

// MARK: - Chapter Divider View

struct ChapterDividerView: View {
    let chapter: ChapterInfo
    let isCompleted: Bool
    let progress: Double
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            // Chapter node
            ChapterNodeView(
                chapter: chapter,
                isCompleted: isCompleted,
                progress: progress
            )
            
            // Chapter title
            VStack(spacing: Spacing.xs) {
                Text(chapter.title)
                    .font(.trading101Headline())
                    .foregroundColor(Color.trading101.textPrimary)
                    .multilineTextAlignment(.center)
                
                HStack(spacing: Spacing.sm) {
                    Image(systemName: "bolt.fill")
                        .foregroundColor(Color.trading101.xpGold)
                    Text("\(chapter.totalXP) XP")
                        .foregroundColor(Color.trading101.textSecondary)
                    
                    Text("•")
                        .foregroundColor(Color.trading101.textMuted)
                    
                    Text("\(chapter.lessons.count) leçons")
                        .foregroundColor(Color.trading101.textSecondary)
                }
                .font(.trading101Caption())
            }
            .padding(.horizontal, Spacing.xl)
        }
        .padding(.vertical, Spacing.lg)
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.trading101.background
            .ignoresSafeArea()
        
        VStack(spacing: 40) {
            HStack(spacing: 30) {
                LessonNodeView(
                    lesson: LessonData(
                        id: "1",
                        title: "Test",
                        xpReward: 30,
                        estimatedDuration: "5 min",
                        badgeUnlocked: nil,
                        prerequisites: [],
                        blocks: [],
                        finalQuiz: nil,
                        completion: LessonCompletion(message: "", xpEarned: 30, totalChapterXP: nil, badgeEarned: nil, chapterComplete: nil, nextLesson: nil, nextChapter: nil)
                    ),
                    state: .completed,
                    index: 0,
                    onTap: {}
                )
                
                LessonNodeView(
                    lesson: LessonData(
                        id: "2",
                        title: "Test",
                        xpReward: 30,
                        estimatedDuration: "5 min",
                        badgeUnlocked: nil,
                        prerequisites: [],
                        blocks: [],
                        finalQuiz: nil,
                        completion: LessonCompletion(message: "", xpEarned: 30, totalChapterXP: nil, badgeEarned: nil, chapterComplete: nil, nextLesson: nil, nextChapter: nil)
                    ),
                    state: .current,
                    index: 1,
                    onTap: {}
                )
                
                LessonNodeView(
                    lesson: LessonData(
                        id: "3",
                        title: "Test",
                        xpReward: 30,
                        estimatedDuration: "5 min",
                        badgeUnlocked: nil,
                        prerequisites: [],
                        blocks: [],
                        finalQuiz: nil,
                        completion: LessonCompletion(message: "", xpEarned: 30, totalChapterXP: nil, badgeEarned: nil, chapterComplete: nil, nextLesson: nil, nextChapter: nil)
                    ),
                    state: .locked,
                    index: 2,
                    onTap: {}
                )
            }
        }
    }
}
