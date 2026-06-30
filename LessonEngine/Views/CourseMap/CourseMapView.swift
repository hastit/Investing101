import SwiftUI
import UIKit

// MARK: - Course Map View

struct CourseMapView: View {
    @StateObject private var mapManager = CourseMapManager()
    @State private var selectedLesson: LessonData?
    @State private var showLessonPlayer = false
    @State private var scrollOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.trading101.background,
                    Color.trading101.background.opacity(0.95),
                    Color(hex: "0D1B21")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            if mapManager.isLoading {
                LoadingView()
            } else {
                VStack(spacing: 0) {
                    // Header
                    CourseMapHeader(
                        totalXP: mapManager.totalXP,
                        streak: mapManager.currentStreak,
                        progress: mapManager.moduleProgress,
                        completedCount: mapManager.completedLessonsCount,
                        totalCount: mapManager.totalLessonsCount
                    )
                    
                    // Scrollable course map
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(mapManager.chapters, id: \.chapter.id) { chapterData in
                                ChapterMapSection(
                                    chapter: chapterData.chapter,
                                    mapManager: mapManager,
                                    onLessonTap: { lesson in
                                        selectedLesson = lesson
                                        showLessonPlayer = true
                                    }
                                )
                            }
                            
                            // Bottom padding
                            Color.clear.frame(height: 100)
                        }
                        .padding(.top, Spacing.lg)
                    }
                }
            }
        }
        .task {
            await mapManager.loadCourseData()
        }
        .fullScreenCover(isPresented: $showLessonPlayer) {
            if let lesson = selectedLesson {
                LessonPlayerView(
                    lesson: lesson,
                    onClose: {
                        showLessonPlayer = false
                    },
                    onComplete: { completedLesson, xpEarned in
                        mapManager.completeLesson(completedLesson, xpEarned: xpEarned)
                        showLessonPlayer = false
                    }
                )
            }
        }
    }
}

// MARK: - Chapter Map Section

struct ChapterMapSection: View {
    let chapter: ChapterInfo
    @ObservedObject var mapManager: CourseMapManager
    let onLessonTap: (LessonData) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Chapter header
            ChapterDividerView(
                chapter: chapter,
                isCompleted: mapManager.isChapterCompleted(chapter),
                progress: mapManager.getChapterProgress(chapter)
            )
            
            // Lessons path
            LessonPathView(
                lessons: chapter.lessons,
                mapManager: mapManager,
                onLessonTap: onLessonTap
            )
        }
    }
}

// MARK: - Lesson Path View

struct LessonPathView: View {
    let lessons: [LessonData]
    @ObservedObject var mapManager: CourseMapManager
    let onLessonTap: (LessonData) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(lessons.enumerated()), id: \.element.id) { index, lesson in
                let state = mapManager.getLessonState(lesson)
                let nextState = index < lessons.count - 1 ? mapManager.getLessonState(lessons[index + 1]) : state
                let offset = CourseMapLayout.getHorizontalOffset(for: index, totalInGroup: lessons.count)
                let nextOffset = index < lessons.count - 1 ? CourseMapLayout.getHorizontalOffset(for: index + 1, totalInGroup: lessons.count) : offset
                
                VStack(spacing: 0) {
                    // Lesson node with title
                    LessonNodeWithTitle(
                        lesson: lesson,
                        state: state,
                        index: index,
                        offset: offset,
                        onTap: {
                            if state != .locked {
                                triggerHaptic()
                                onLessonTap(lesson)
                            }
                        }
                    )
                    
                    // Path connector to next lesson
                    if index < lessons.count - 1 {
                        PathConnectorView(
                            startOffset: offset,
                            endOffset: nextOffset,
                            state: state,
                            nextState: nextState
                        )
                        .frame(height: 60)
                    }
                }
            }
        }
        .padding(.vertical, Spacing.md)
    }
    
    private func triggerHaptic() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
}

// MARK: - Lesson Node With Title

struct LessonNodeWithTitle: View {
    let lesson: LessonData
    let state: LessonNodeState
    let index: Int
    let offset: CGFloat
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: Spacing.sm) {
            LessonNodeView(
                lesson: lesson,
                state: state,
                index: index,
                onTap: onTap
            )
            
            // Lesson title
            Text(lesson.title)
                .font(.trading101Caption())
                .foregroundColor(state == .locked ? Color.trading101.textMuted : Color.trading101.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 140)
        }
        .offset(x: offset)
    }
}

// MARK: - Course Map Header

struct CourseMapHeader: View {
    let totalXP: Int
    let streak: Int
    let progress: Double
    let completedCount: Int
    let totalCount: Int
    
    @State private var animatedXP: Int = 0
    
    var body: some View {
        VStack(spacing: Spacing.md) {
            // Top stats row
            HStack {
                // XP Counter
                StatPill(
                    icon: "bolt.fill",
                    value: "\(animatedXP)",
                    color: Color.trading101.xpGold
                )
                
                Spacer()
                
                // Streak
                StatPill(
                    icon: "flame.fill",
                    value: streak > 0 ? "\(streak)" : "-",
                    color: Color.trading101.streakOrange
                )
                
                Spacer()
                
                // Progress
                StatPill(
                    icon: "chart.bar.fill",
                    value: "\(Int(progress * 100))%",
                    color: Color.trading101.primary
                )
            }
            .padding(.horizontal, Spacing.lg)
            
            // Module title and progress
            VStack(spacing: Spacing.sm) {
                Text("Module 1")
                    .font(.trading101Caption())
                    .foregroundColor(Color.trading101.textMuted)
                    .tracking(1.5)
                
                Text("Bases de l'investissement")
                    .font(.trading101Headline())
                    .foregroundColor(Color.trading101.textPrimary)
                
                // Progress bar
                HStack(spacing: Spacing.sm) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.trading101.cardBackground)
                            
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.trading101.primary, Color.trading101.success],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * progress)
                        }
                    }
                    .frame(height: 8)
                    
                    Text("\(completedCount)/\(totalCount)")
                        .font(.trading101Caption())
                        .foregroundColor(Color.trading101.textSecondary)
                        .frame(width: 40, alignment: .trailing)
                }
                .padding(.horizontal, Spacing.xl)
            }
        }
        .padding(.vertical, Spacing.lg)
        .background(
            LinearGradient(
                colors: [
                    Color.trading101.cardBackground.opacity(0.9),
                    Color.trading101.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .onAppear {
            withAnimation(.linear(duration: 0.5)) {
                animatedXP = totalXP
            }
        }
        .onChange(of: totalXP) { _, newValue in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                animatedXP = newValue
            }
        }
    }
}

// MARK: - Stat Pill

struct StatPill: View {
    let icon: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
        )
        .overlay(
            Capsule()
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Loading View

struct LoadingView: View {
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: Spacing.lg) {
            Circle()
                .trim(from: 0, to: 0.7)
                .stroke(Color.trading101.primary, lineWidth: 4)
                .frame(width: 50, height: 50)
                .rotationEffect(.degrees(isAnimating ? 360 : 0))
                .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isAnimating)
            
            Text("Chargement...")
                .font(.trading101Body())
                .foregroundColor(Color.trading101.textSecondary)
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Preview

#Preview {
    CourseMapView()
}
