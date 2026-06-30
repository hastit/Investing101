import SwiftUI

// MARK: - Shake Animation

struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 10
    var shakesPerUnit = 3
    var animatableData: CGFloat
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX:
            amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)),
            y: 0))
    }
}

extension View {
    func shake(trigger: Bool) -> some View {
        modifier(ShakeModifier(trigger: trigger))
    }
}

struct ShakeModifier: ViewModifier {
    let trigger: Bool
    @State private var shakeAmount: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .modifier(ShakeEffect(animatableData: shakeAmount))
            .onChange(of: trigger) { _, newValue in
                if newValue {
                    withAnimation(.linear(duration: 0.4)) {
                        shakeAmount = 1
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        shakeAmount = 0
                    }
                }
            }
    }
}

// MARK: - Bounce Animation

struct BounceEffect: ViewModifier {
    let trigger: Bool
    @State private var scale: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onChange(of: trigger) { _, newValue in
                if newValue {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.3)) {
                        scale = 1.2
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            scale = 1.0
                        }
                    }
                }
            }
    }
}

extension View {
    func bounce(trigger: Bool) -> some View {
        modifier(BounceEffect(trigger: trigger))
    }
}

// MARK: - Confetti

struct ConfettiView: View {
    @State private var confetti: [ConfettiPiece] = []
    let isActive: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(confetti) { piece in
                    ConfettiPieceView(piece: piece)
                }
            }
            .onChange(of: isActive) { _, newValue in
                if newValue {
                    createConfetti(in: geometry.size)
                }
            }
        }
        .allowsHitTesting(false)
    }
    
    private func createConfetti(in size: CGSize) {
        confetti = (0..<50).map { _ in
            ConfettiPiece(
                position: CGPoint(x: size.width / 2, y: -20),
                color: [Color.trading101.primary, Color.trading101.secondary, Color.trading101.xpGold, Color.trading101.accent].randomElement()!,
                size: CGFloat.random(in: 8...14),
                rotation: Double.random(in: 0...360),
                velocity: CGPoint(
                    x: CGFloat.random(in: -200...200),
                    y: CGFloat.random(in: 400...800)
                )
            )
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            confetti = []
        }
    }
}

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var position: CGPoint
    let color: Color
    let size: CGFloat
    var rotation: Double
    var velocity: CGPoint
}

struct ConfettiPieceView: View {
    let piece: ConfettiPiece
    @State private var currentPosition: CGPoint
    @State private var currentRotation: Double
    
    init(piece: ConfettiPiece) {
        self.piece = piece
        self._currentPosition = State(initialValue: piece.position)
        self._currentRotation = State(initialValue: piece.rotation)
    }
    
    var body: some View {
        Rectangle()
            .fill(piece.color)
            .frame(width: piece.size, height: piece.size * 0.6)
            .rotationEffect(.degrees(currentRotation))
            .position(currentPosition)
            .onAppear {
                withAnimation(.linear(duration: 2.5)) {
                    currentPosition = CGPoint(
                        x: piece.position.x + piece.velocity.x,
                        y: piece.position.y + piece.velocity.y
                    )
                    currentRotation = piece.rotation + 720
                }
            }
    }
}

// MARK: - Pulse Animation

struct PulseEffect: ViewModifier {
    let isAnimating: Bool
    @State private var scale: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .onAppear {
                if isAnimating {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        scale = 1.1
                    }
                }
            }
            .onChange(of: isAnimating) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                        scale = 1.1
                    }
                } else {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        scale = 1.0
                    }
                }
            }
    }
}

extension View {
    func pulse(isAnimating: Bool) -> some View {
        modifier(PulseEffect(isAnimating: isAnimating))
    }
}

// MARK: - Glow Effect

struct GlowEffect: ViewModifier {
    let color: Color
    let radius: CGFloat
    let isActive: Bool
    
    func body(content: Content) -> some View {
        content
            .shadow(color: isActive ? color.opacity(0.6) : .clear, radius: radius)
            .shadow(color: isActive ? color.opacity(0.4) : .clear, radius: radius * 1.5)
            .animation(.easeInOut(duration: 0.5), value: isActive)
    }
}

extension View {
    func glow(color: Color, radius: CGFloat = 10, isActive: Bool = true) -> some View {
        modifier(GlowEffect(color: color, radius: radius, isActive: isActive))
    }
}

// MARK: - Slide Transition

extension AnyTransition {
    static var slideFromRight: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }
    
    static var slideFromBottom: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .bottom).combined(with: .opacity),
            removal: .opacity
        )
    }
    
    static var scaleAndFade: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.8).combined(with: .opacity),
            removal: .scale(scale: 1.1).combined(with: .opacity)
        )
    }
}

// MARK: - XP Floating Animation

struct FloatingXPView: View {
    let xp: Int
    let startPosition: CGPoint
    @State private var opacity: Double = 1.0
    @State private var offset: CGFloat = 0
    @State private var scale: CGFloat = 0.5
    
    var body: some View {
        Text("+\(xp) XP")
            .font(.trading101XP())
            .foregroundColor(Color.trading101.xpGold)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(y: offset)
            .position(startPosition)
            .onAppear {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    scale = 1.2
                }
                withAnimation(.easeOut(duration: 1.5)) {
                    offset = -100
                    opacity = 0
                }
            }
    }
}

// MARK: - Preview

#Preview("Animations") {
    VStack(spacing: 40) {
        Text("Shake Me")
            .padding()
            .background(Color.trading101.error)
            .cornerRadius(10)
            .shake(trigger: true)
        
        Text("Bounce Me")
            .padding()
            .background(Color.trading101.success)
            .cornerRadius(10)
            .bounce(trigger: true)
        
        Text("Pulse Me")
            .padding()
            .background(Color.trading101.secondary)
            .cornerRadius(10)
            .pulse(isAnimating: true)
        
        Text("Glow Me")
            .padding()
            .background(Color.trading101.primary)
            .cornerRadius(10)
            .glow(color: Color.trading101.primary, radius: 15, isActive: true)
    }
    .padding()
    .background(Color.trading101.background)
}
