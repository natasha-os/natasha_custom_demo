import SwiftUI

struct ScratchcardView: View {
    @EnvironmentObject var rewardsManager: RewardsManager
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var scratchPoints: [CGPoint] = []
    @State private var scratchProgress: CGFloat = 0
    @State private var isRevealed = false
    @State private var isWinner = false
    @State private var prizeAmount = 0
    @State private var gameComplete = false
    @State private var pulseAnimation = false

    private let prizes = [50, 100, 250, 500, 1000]
    private let brushRadius: CGFloat = 30
    private let revealThreshold: CGFloat = 25

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.tertiaryText)
                }
            }
            .padding(.horizontal, 20)

            // Sparkle icon
            Image(systemName: "sparkles")
                .font(.system(size: 40))
                .foregroundColor(.brandPurple)
                .scaleEffect(pulseAnimation && isWinner ? 1.3 : 1.0)
                .animation(isWinner ? .easeInOut(duration: 0.8).repeatForever() : .default, value: pulseAnimation)

            Text("Daily Scratchcard")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primaryText)

            Text("Scratch to reveal your prize!")
                .font(.subheadline)
                .foregroundColor(.secondaryText)

            // Scratchcard area
            ZStack {
                // Prize underneath
                prizeReveal

                // Scratch overlay
                if !isRevealed {
                    ScratchOverlay(
                        scratchPoints: $scratchPoints,
                        scratchProgress: $scratchProgress,
                        brushRadius: brushRadius
                    )
                    .onChange(of: scratchProgress) { progress in
                        if progress >= revealThreshold && !isRevealed {
                            revealPrize()
                        }
                    }
                }
            }
            .frame(height: 200)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardBorder, lineWidth: 1)
            )
            .padding(.horizontal, 20)

            // Result / Reset
            if gameComplete {
                Button(action: resetGame) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        Text("Play Again")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.brandPurple)
                    .cornerRadius(12)
                    .shadow(color: .brandPurple.opacity(0.25), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
            }

            Spacer()
        }
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
        .onAppear {
            isWinner = Bool.random()
            prizeAmount = prizes.randomElement() ?? 50
        }
    }

    private var prizeReveal: some View {
        VStack(spacing: 12) {
            if isWinner {
                Image(systemName: "star.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.brandPurple)
                Text("You Won!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.brandPurple)
                Text("+\(prizeAmount) Points")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primaryText)
            } else {
                Image(systemName: "xmark.circle")
                    .font(.system(size: 36))
                    .foregroundColor(.tertiaryText)
                Text("Try Again!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.secondaryText)
                Text("Better luck next time")
                    .font(.subheadline)
                    .foregroundColor(.tertiaryText)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.sectionBackground)
    }

    private func revealPrize() {
        withAnimation(.spring()) {
            isRevealed = true
            gameComplete = true
        }

        if isWinner {
            pulseAnimation = true
            rewardsManager.addPoints(prizeAmount, for: authManager.currentUser)

            NotificationCenter.default.post(
                name: .showConfettiCelebration,
                object: nil,
                userInfo: ["points": prizeAmount]
            )

            OneSignalService.shared.trackEvent(
                name: "scratchcard_club_game",
                properties: ["winner": true, "points_won": prizeAmount]
            )
        } else {
            OneSignalService.shared.trackEvent(
                name: "scratchcard_club_game",
                properties: ["winner": false, "points_won": 0]
            )
        }

        NotificationCenter.default.post(name: .syncOneSignalTags, object: nil)
    }

    private func resetGame() {
        scratchPoints = []
        scratchProgress = 0
        isRevealed = false
        gameComplete = false
        pulseAnimation = false
        isWinner = Bool.random()
        prizeAmount = prizes.randomElement() ?? 50
    }
}

// MARK: - Scratch Overlay

struct ScratchOverlay: View {
    @Binding var scratchPoints: [CGPoint]
    @Binding var scratchProgress: CGFloat
    let brushRadius: CGFloat

    @State private var pointCount = 0

    var body: some View {
        Canvas { context, size in
            // Fill with brand purple
            context.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .color(.brandPurple)
            )

            // "SCRATCH HERE" text
            context.draw(
                Text("SCRATCH HERE")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.8)),
                at: CGPoint(x: size.width / 2, y: size.height / 2)
            )

            // Erase scratched areas
            context.blendMode = .destinationOut
            for point in scratchPoints {
                let rect = CGRect(
                    x: point.x - brushRadius,
                    y: point.y - brushRadius,
                    width: brushRadius * 2,
                    height: brushRadius * 2
                )
                context.fill(Path(ellipseIn: rect), with: .color(.white))
            }
        }
        .compositingGroup()
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let point = value.location
                    scratchPoints.append(point)
                    pointCount += 1

                    // Haptic every 5th point
                    if pointCount % 5 == 0 {
                        let generator = UIImpactFeedbackGenerator(style: .light)
                        generator.impactOccurred()
                    }

                    // Interpolate between last two points
                    if scratchPoints.count >= 2 {
                        let lastPoint = scratchPoints[scratchPoints.count - 2]
                        let dx = point.x - lastPoint.x
                        let dy = point.y - lastPoint.y
                        let distance = sqrt(dx * dx + dy * dy)
                        let steps = max(Int(distance / (brushRadius * 0.5)), 1)
                        for i in 1..<steps {
                            let t = CGFloat(i) / CGFloat(steps)
                            let interpolated = CGPoint(
                                x: lastPoint.x + dx * t,
                                y: lastPoint.y + dy * t
                            )
                            scratchPoints.append(interpolated)
                        }
                    }

                    // Estimate progress based on unique grid cells covered
                    scratchProgress = min(CGFloat(scratchPoints.count) / 100.0 * 25.0, 100)
                }
        )
    }
}
