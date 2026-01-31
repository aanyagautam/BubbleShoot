import SwiftUI

struct ShooterView: View {

    /// Callback when a bubble is fired
    var onShoot: (CGFloat, Color) -> Void

    // MARK: - State
    @State private var angle: CGFloat = 0
    @State private var bubbleColor: Color = [.red, .green, .blue, .pink].randomElement()!
    @State private var isDragging = false
    @State private var scale: CGFloat = 1.0

    // MARK: - Constants
    private let shooterRadius: CGFloat = 30
    private let maxAngle: CGFloat = 75
    private let dotCount = 10
    private let dotSpacing: CGFloat = 25
    private let colors: [Color] = [.red, .green, .blue, .pink]

    var body: some View {
        GeometryReader { geo in
            let centerX = geo.size.width / 2
            let bottomY = geo.size.height - 44

            ZStack {

                //Adaptive background (important for Light Mode)
                Color(.systemBackground)

                // 1️⃣ Trajectory Dots (NOW VISIBLE IN LIGHT MODE)
                if isDragging {
                    trajectoryView(originX: centerX, originY: bottomY)
                        .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                }

                // 2️⃣ Shooter Base & Arrow
                ZStack {

                    // 🔺 Arrow Indicator (adaptive color)
                    Capsule()
                        .fill(Color.primary.opacity(0.8)) // ✅ FIX
                        .frame(width: 4, height: 55)
                        .offset(y: -25)
                        .rotationEffect(.degrees(Double(angle)))

                    // 🔵 Shooter Bubble
                    Circle()
                        .fill(bubbleColor.gradient)
                        .frame(width: shooterRadius * 2, height: shooterRadius * 2)
                        .shadow(color: bubbleColor.opacity(0.4), radius: 10)
                        .scaleEffect(scale)
                }
                .position(x: centerX, y: bottomY)
            }
            .contentShape(Rectangle())
            .background(Color.brown)
            .foregroundColor(.cyan)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        updateShootingState(value: value, x: centerX, y: bottomY)
                    }
                    .onEnded { _ in
                        fireBubble(x: centerX, y: bottomY)
                    }
            )
        }
    }

    // MARK: - Trajectory View (Dots)
    private func trajectoryView(originX: CGFloat, originY: CGFloat) -> some View {
        ForEach(1...dotCount, id: \.self) { i in
            let rad = angle * .pi / 180
            let dist = CGFloat(i) * dotSpacing

            Circle()
                .fill(Color.primary.opacity(1.0 - Double(i) / Double(dotCount + 2))) // ✅ FIX
                .frame(width: 6, height: 6)
                .position(
                    x: originX + sin(rad) * dist,
                    y: originY - cos(rad) * dist
                )
        }
    }

    // MARK: - Drag Logic
    private func updateShootingState(value: DragGesture.Value, x: CGFloat, y: CGFloat) {
        withAnimation(.interactiveSpring()) {
            isDragging = true
            scale = 1.1

            let dx = value.location.x - x
            let dy = y - value.location.y
            let radians = atan2(dx, dy)
            let degrees = radians * 180 / .pi

            angle = min(max(degrees, -maxAngle), maxAngle)
        }
    }

    // MARK: - Fire Bubble
    private func fireBubble(x: CGFloat, y: CGFloat) {

        // 🔔 Haptic feedback
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        var bubble = Bubble(
            x: x,
            y: y,
            color: bubbleColor,
            size: shooterRadius * 2,
            points: 1
        )
        
        onShoot(angle, bubbleColor)

        // 🔄 Reset shooter
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            isDragging = false
            scale = 1.0
            bubbleColor = colors.randomElement() ?? .blue
        }
    }
}

#Preview {
    ShooterView { _, _ in }
}
