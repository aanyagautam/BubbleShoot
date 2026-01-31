//
//  HighScore.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

import SwiftUI

struct HighScore: View {
    // 2026 Standard for dismissing views
    @Environment(\.dismiss) private var dismiss
    @State private var scores: [(name: String, score: Int)] = []
    
    
    //Add: “Edit Name” functionality inside Leaderboard so user can change player name and it should update UserDefaults + UI.
    
    @State private var showEditAlert = false
    @State private var editedName = ""
    @State private var selectedIndex: Int?
    
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Leaderboard")
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                .padding(.top)
            
            if scores.isEmpty {
                VStack {
                    Spacer()
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.yellow.gradient)
                    Text("No scores yet. Start popping!")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(scores.indices, id: \.self) { index in
                        HStack {
                            Text("\(index + 1)")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(index >=  0 ? Color.blue : Color.gray)
                                .clipShape(Circle())
                            Button {
                                selectedIndex = index
                                editedName = ""                   // ✅ empty = replace
                                showEditAlert = true
                            }
                            label: {
                                Text(scores[index].name)
                                    .font(.headline)
//                                    .foregroundStyle(.primary)
                                    .foregroundStyle(.black)//dark mode case
                            }
                            
                            Spacer()
                            
                            Text("\(scores[index].score)")
                                .font(.title3.bold())
                                .foregroundStyle(.pink.gradient)
                        }
                        .padding()
                        .background(RoundedRectangle(cornerRadius: 12).fill(.white.opacity(0.7)))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            
            // Return to Main Button
            Button {
                dismiss() // This correctly pops the view off the NavigationStack
            } label: {
                Text("Back to Menu")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Capsule().fill(Color.blue.gradient))
                    .padding(.horizontal, 40)
            }
            .padding(.bottom, 30)
        }
        .navigationBarBackButtonHidden(true) // Hide default back button for custom design
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.1), Color.pink.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            ).ignoresSafeArea()
        )
        .onAppear(perform: loadScores)
        .background(Color.white)//
        
        //add: edit func call hear
        .alert("Edit Player Name", isPresented: $showEditAlert) {
            TextField(
                selectedIndex != nil ? scores[selectedIndex!].name : "Enter new name",
                text: $editedName
            )
            
            Button("Save") {
                if let index = selectedIndex {
                    // ✅ Prevent saving same name
                    guard editedName != scores[index].name else { return }
                    
                    updatePlayerName(
                        oldName: scores[index].name,
                        newName: editedName
                    )
                }
            }
            Button("Cancel", role: .cancel) { }
        }
    }
    
    //Add: update user default logic
    private func updatePlayerName(oldName: String, newName: String) {
        guard !newName.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let key = "HighScores"
        
        guard var savedScores = UserDefaults.standard.array(forKey: key) as? [[String: Any]] else {
            return
        }
        
        for i in 0..<savedScores.count {
            if savedScores[i]["name"] as? String == oldName {
                savedScores[i]["name"] = newName
            }
        }
        
        UserDefaults.standard.set(savedScores, forKey: key)
        loadScores()   // 🔄 Refresh UI
    }
    
    
    private func loadScores() {
        if let savedScores = UserDefaults.standard.array(forKey: "HighScores") as? [[String: Any]] {
            let loadedScores = savedScores.compactMap { dict -> (name: String, score: Int)? in
                guard let name = dict["name"] as? String,
                      let score = dict["score"] as? Int else { return nil }
                return (name: name, score: score)
            }
            
            // Group by name to show only the best score per player
            let uniqueDict = Dictionary(grouping: loadedScores, by: { $0.name })
                .compactMapValues { $0.max(by: { $0.score < $1.score }) }
            
            self.scores = Array(uniqueDict.values).sorted { $0.score > $1.score }
        }
    }
}

#Preview {
    HighScore()
}

