import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let size: CGFloat
    let color: Color
    let rotation: Double
    let velocity: CGFloat
}

struct ConfettiView: View {
    let pointsAwarded: Int
    @State private var pieces: [ConfettiPiece] = []
    @State private var animateText = false
    @State private var timer: Timer?

    private let purplePalette: [Color] = [
        .brandPurple, Color(hex: "6366F1"), Color(hex: "8B5CF6"),
        .blue, .successGreen, .pink
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Confetti pieces
                ForEach(pieces) { piece in
                    Circle()
                        .fill(piece.color)
                        .frame(width: piece.size, height: piece.size)
                        .rotationEffect(.degrees(piece.rotation))
                        .position(x: piece.x, y: piece.y)
                }

                // Points text
                if pointsAwarded > 0 {
                    VStack(spacing: 8) {
                        Text("+\(pointsAwarded)")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .foregroundColor(.brandPurple)
                        Text("Points!")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.primaryText)
                    }
                    .scaleEffect(animateText ? 1.0 : 0.3)
                    .opacity(animateText ? 1.0 : 0.0)
                    .animation(.spring(response: 0.5, dampingFraction: 0.6), value: animateText)
                }
            }
            .onAppear {
                startConfetti(in: geometry.size)
                withAnimation {
                    animateText = true
                }
            }
            .onDisappear {
                timer?.invalidate()
                timer = nil
            }
        }
        .allowsHitTesting(false)
    }

    private func startConfetti(in size: CGSize) {
        // Initial burst
        for _ in 0..<30 {
            pieces.append(makePiece(in: size))
        }

        // Ongoing stream
        var count = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { t in
            count += 1
            if count > 20 || pieces.count >= 100 {
                t.invalidate()
                return
            }
            for _ in 0..<3 {
                pieces.append(makePiece(in: size))
            }
        }

        // Animate fall
        withAnimation(.easeIn(duration: 4.0)) {
            for i in pieces.indices {
                pieces[i].y = size.height + 50
            }
        }
    }

    private func makePiece(in size: CGSize) -> ConfettiPiece {
        ConfettiPiece(
            x: CGFloat.random(in: 0...size.width),
            y: CGFloat.random(in: -50...size.height * 0.3),
            size: CGFloat.random(in: 4...12),
            color: purplePalette.randomElement() ?? .brandPurple,
            rotation: Double.random(in: 0...360),
            velocity: CGFloat.random(in: 1...3)
        )
    }
}

// MARK: - Confetti Celebration Modifier

struct ConfettiCelebrationModifier: ViewModifier {
    @Binding var isShowing: Bool
    let pointsAwarded: Int

    func body(content: Content) -> some View {
        ZStack {
            content
            if isShowing {
                ConfettiView(pointsAwarded: pointsAwarded)
                    .ignoresSafeArea()
                    .zIndex(1000)
                    .transition(.opacity)
            }
        }
    }
}

extension View {
    func confettiCelebration(isShowing: Binding<Bool>, pointsAwarded: Int) -> some View {
        modifier(ConfettiCelebrationModifier(isShowing: isShowing, pointsAwarded: pointsAwarded))
    }
}
