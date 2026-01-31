//
//  ContentView.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

import SwiftUI

//create a new enum file cauze NaviagationPath
enum Route: Hashable {
    case settings
    case game(SettingsModel)
}

struct ContentView: View {
    @State private var bounce = false
    
    //Create a navigationPath
    @State private var navPath = NavigationPath()
    
    var body: some View {
        //(old use without navigationPath)     NavigationStack {
        
        NavigationStack(path: $navPath) {
            VStack(spacing: 30) {
                Text("Bubble Pop")
                    .font(.system(size: 56, weight: .black, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.blue, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .scaleEffect(bounce ? 1.05 : 0.95)
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: bounce)
                
                Button {
                    navPath.append(Route.settings)
                } label: {
                    Text("Play Game")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 50)
                        .padding(.vertical, 15)
                        .background(Capsule().fill(Color.blue.gradient))
                }
                
                NavigationLink("Leaderboard", destination: HighScore())
            }
            
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.blue.opacity(0.05).ignoresSafeArea())
            .onAppear { bounce = true }
            .background(Color.white)//Dark mode–safe background
            
            .navigationDestination(for: Route.self) { route in
                switch route {
                    
                case .settings:
                    SettingsView(path: $navPath)
                    
                case .game(let settings):
                    GameView(settings: settings, path: $navPath)
                }
            }
        }
    }
}
#Preview {
    ContentView()
}
