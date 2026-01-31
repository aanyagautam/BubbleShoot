//
//  SettingsView.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

import SwiftUI

// MARK: - Active Alert
enum ActiveAlert {
    case timeWarning, bubbleWarning, nameWarning
}

struct SettingsView: View {
    
    // ✅ REQUIRED for NavigationPath-based navigation
    @Binding var path: NavigationPath
    
    @StateObject private var vm = SettingsViewModel()
    
    var body: some View {
        VStack(spacing: 25) {
            
            Text("Settings")
                .font(.largeTitle.bold())
            
            VStack(alignment: .leading) {
                Text("Player Name")
                    .font(.headline)
                
                TextField("Enter Name", text: $vm.playerName)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading) {
                Text("Game Time: \(Int(vm.gameTime))s")
                    .font(.headline)
                
                Slider(value: $vm.gameTime, in: 10...60, step: 5)
            }
            
            VStack(alignment: .leading) {
                Text("Bubbles on Screen: \(Int(vm.maxBubbles))")
                    .font(.headline)
                
                Slider(value: $vm.maxBubbles, in: 5...20, step: 1)
            }
            
            Button {
                let settings = SettingsModel(
                    name: vm.playerName,
                    time: Int(vm.gameTime),
                    maxBubbles: Int(vm.maxBubbles)
                )
                
                // ✅ PATH-BASED NAVIGATION
                path.append(Route.game(settings))
                
            } label: {
                Text("Start Game")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(vm.playerName.isEmpty ? Color.gray : Color.green)
                    .cornerRadius(12)
            }
            .disabled(vm.playerName.isEmpty)
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    SettingsView(path: .constant(NavigationPath()))
}
