//
//  GameView.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

import SwiftUI

struct GameView: View {
    
    // MARK: - Properties
    let settings: SettingsModel
    
    // NavigationPath binding (received from previous screen)
    @Binding var path: NavigationPath
    
    // Game States
    @State private var score = 0
    @State private var bubbles: [Bubble] = []
    @State private var timeRemaining: Int
    @State private var showGameOver = false
    
    @State private var playAreaSize: CGSize = .zero
    
    // Constants
    private let bubbleSize: CGFloat = 45
    
    // MARK: - Initializer
    
    init(settings: SettingsModel, path: Binding<NavigationPath>) {
        self.settings = settings
        self._path = path
        _timeRemaining = State(initialValue: settings.time)
    }
    
    // MARK: - UI
    
    var body: some View {
        VStack {
            
            // 🔝 Top Score + Timer Bar
            HStack {
                Text("Score: \(score)")
                    .font(.title2.bold())
                
                Spacer()
                
                Text("⏱ \(timeRemaining)s")
                    .font(.title2.bold())
                
                Button("Back") {
                    saveScore()
                    path = NavigationPath() // Clear navigation stack
                }
            }
            .padding()
            
            // 🎯 Bubble Grid Area
            GeometryReader { geo in
                ZStack {
                    ForEach(bubbles) { bubble in
                        Circle()
                            .fill(bubble.color.gradient)
                            .frame(width: bubbleSize, height: bubbleSize)
                            .position(x: bubble.x, y: bubble.y)
                            .transition(.scale)
                    }
                }
                
                .onAppear {
                    playAreaSize = geo.size
                    setupGrid(in: geo.size)
                }
            }
            .frame(maxHeight: .infinity)
            
            // 🔫 Shooter View (Trajectory visible in Light & Dark mode)
            ShooterView { newBubble, angle in
                fireBubble(angle: newBubble, color: angle)
            }
            .frame(height: 180)
        }
        // ✅ IMPORTANT: Adaptive background (fixes Light Mode issue)
        .background(Color(.systemBackground))
        .ignoresSafeArea(edges: .bottom)
        
        .navigationBarBackButtonHidden(true)
        .onAppear(perform: startTimer)
        
        // 🛑 Game Over Alert
        .alert("Game Over", isPresented: $showGameOver) {
            Button("Main Menu") {
                saveScore()
                path = NavigationPath() // Go to root
            }
        } message: {
            Text("Final Score: \(score)")
        }
    }
    
    // MARK: - Save Score
    private func saveScore() {
        let newScore: [String: Any] = [
            "name": settings.name,
            "score": score
        ]
        
        let key = "HighScores"
        var savedScores = UserDefaults.standard.array(forKey: key) as? [[String: Any]] ?? []
        savedScores.append(newScore)
        UserDefaults.standard.set(savedScores, forKey: key)
    }
    
    // MARK: - Setup Initial Bubble Grid
    private func setupGrid(in size: CGSize) {
        bubbles.removeAll()
        
        let count = settings.maxBubbles
        let columns = Int(size.width / (bubbleSize + 5))
        
        for i in 0..<count {
            let row = i / columns
            let col = i % columns
            
            bubbles.append(
                Bubble(
                    x: (bubbleSize / 2 + 10) + CGFloat(col) * (bubbleSize + 5),
                    y: (bubbleSize / 2 + 20) + CGFloat(row) * (bubbleSize + 5),
                    color: [.red, .blue, .green, .pink, .yellow].randomElement()!,
                    size: bubbleSize,
                    points: 10
                )
            )
        }
    }
    
    // MARK: - Fire Bubble Logic
    
//    private func fireBubble(angle: CGFloat, color: Color) {
//        
//        let startX = playAreaSize.width / 2      // shooter is centered
//        let startY = playAreaSize.height - 20   // just above shooter
//        
//        var movingBubble = Bubble(
//            x: startX,
//            y: startY,
//            color: color,
//            size: bubbleSize,
//            points: 1
//        )
//        
//        movingBubble.id = UUID()
//        bubbles.append(movingBubble)
//        
//        let speed: CGFloat = 14
//        let radians = angle * .pi / 180
//        let dx = sin(radians) * speed
//        let dy = cos(radians) * speed
//        
//        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
//            guard let index = bubbles.firstIndex(where: { $0.id == movingBubble.id }) else {
//                timer.invalidate()
//                return
//            }
//            
//            bubbles[index].x += dx
//            bubbles[index].y -= dy
//            
//            // Wall bounce
//            if bubbles[index].x <= bubbleSize / 2 ||
//                bubbles[index].x >= playAreaSize.width - bubbleSize / 2 {
//                bubbles[index].x -= dx
//            }
//            
//            // Hit top
//            if bubbles[index].y <= bubbleSize / 2 {
//                timer.invalidate()
//                snapBubble(index)
//            }
//        }
//    }
    
    private func fireBubble(angle: CGFloat, color: Color) {

        let startX = playAreaSize.width / 2
        let startY = playAreaSize.height - 60

        var movingBubble = Bubble(
            x: startX,
            y: startY,
            color: color,
            size: bubbleSize,
            points: 1
        )

        movingBubble.id = UUID()
        bubbles.append(movingBubble)

        let speed: CGFloat = 14
        let radians = angle * .pi / 180
        let dx = sin(radians) * speed
        let dy = cos(radians) * speed

        Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { timer in
            guard let index = bubbles.firstIndex(where: { $0.id == movingBubble.id }) else {
                timer.invalidate()
                return
            }

            bubbles[index].x += dx
            bubbles[index].y -= dy

            // ⛔ Left / Right wall bounce
            if bubbles[index].x <= bubbleSize / 2 ||
                bubbles[index].x >= playAreaSize.width - bubbleSize / 2 {
                bubbles[index].x -= dx
            }

            // ✅ COLLISION WITH OTHER BUBBLES (MAIN FIX)
            for other in bubbles where other.id != movingBubble.id {
                let distance = hypot(
                    bubbles[index].x - other.x,
                    bubbles[index].y - other.y
                )

                if distance <= bubbleSize {
                    timer.invalidate()
                    attachBubble(index, near: other)
                    return
                }
            }

            // ⬆️ Hit top ONLY if no bubble collision
            if bubbles[index].y <= bubbleSize / 2 {
                timer.invalidate()
                snapToTop(index)
            }
        }
    }
    
    //Separate top snap (clean logic)
    private func snapToTop(_ index: Int) {
        let spacing = bubbleSize

        withAnimation(.easeOut(duration: 0.15)) {
            bubbles[index].x =
                round(bubbles[index].x / spacing) * spacing
            bubbles[index].y = bubbleSize / 2
        }
        checkPop(for: bubbles[index].id)
    }

    //Add attachBubble (THIS WAS MISSING)
    private func attachBubble(_ index: Int, near other: Bubble) {

        let spacing = bubbleSize

        withAnimation(.easeOut(duration: 0.15)) {
            bubbles[index].x =
                round(other.x / spacing) * spacing

            bubbles[index].y =
                round((other.y + spacing) / spacing) * spacing
        }

        checkPop(for: bubbles[index].id)
    }

    // MARK: - Check Matching Bubbles
    
    private func checkPop(for id: UUID) {
        guard let startIndex = bubbles.firstIndex(where: { $0.id == id }) else { return }
        
        let targetColor = bubbles[startIndex].color
        var toRemove: Set<UUID> = [id]
        var queue = [bubbles[startIndex]]
        
        // 🔍 Find connected same-color bubbles (BFS)
        while !queue.isEmpty {
            let current = queue.removeFirst()
            
            let neighbors = bubbles.filter { bubble in
                !toRemove.contains(bubble.id) &&
                bubble.color == targetColor &&
                hypot(current.x - bubble.x, current.y - bubble.y) < bubbleSize * 1.2
            }
            
            for bubble in neighbors {
                toRemove.insert(bubble.id)
                queue.append(bubble)
            }
        }
        
        // 🎉 Pop if 3 or more
        if toRemove.count >= 3 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                bubbles.removeAll { toRemove.contains($0.id) }
                score += toRemove.count * 10
            }
            
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            
            // ✅ 🔥 THIS IS THE PLACE 🔥
            // Remove floating / dependent bubbles
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                removeFloatingBubbles()
            }
        }
    }
    
    private func removeFloatingBubbles() {

        var visited = Set<UUID>()
        var queue: [Bubble] = []

        // 1️⃣ Start from top-connected bubbles
        for bubble in bubbles {
            if bubble.y <= bubbleSize {
                queue.append(bubble)
                visited.insert(bubble.id)
            }
        }

        // 2️⃣ BFS to find all supported bubbles
        while !queue.isEmpty {
            let current = queue.removeFirst()

            for neighbor in bubbles where
                !visited.contains(neighbor.id) &&
                hypot(current.x - neighbor.x, current.y - neighbor.y) < bubbleSize * 1.2 {

                visited.insert(neighbor.id)
                queue.append(neighbor)
            }
        }

        // 3️⃣ Remove floating bubbles
        withAnimation(.easeInOut(duration: 0.3)) {
            bubbles.removeAll { !visited.contains($0.id) }
        }
    }
    
    func neighbors(of bubble: Bubble) -> [Bubble] {
        bubbles.filter {
            $0.id != bubble.id &&
            hypot($0.x - bubble.x, $0.y - bubble.y) <= bubbleSize + 6
        }
    }

    // MARK: - Game Timer
    private func startTimer() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                timer.invalidate()
                showGameOver = true
            }
        }
    }
}

#Preview {
    GameView(
        settings: SettingsModel(name: "Bharti", time: 30, maxBubbles: 12),
        path: .constant(NavigationPath())
    )
}
