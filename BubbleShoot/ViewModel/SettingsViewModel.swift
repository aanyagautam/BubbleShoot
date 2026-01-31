//
//  SettingsViewModel.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

//SettingsViewModel → ❌ NOT a Model

//🚫 Uses ObservableObject
//🚫 Uses @Published
//🚫 Manages UI state
//👉 This is a ViewModel, not a Model.

//Important understanding (Interview ready 💡)
//Item    Framework
//ObservableObject    Combine
//@Published    Combine
//@State, @Binding    SwiftUI
//Foundation    Base utilities (String, Date, etc.)
//👉 @Published cannot work without Combine

//import Foundation
//import Combine
//
//class SettingsViewModel: ObservableObject {
//    @Published var playerName: String = ""
//}

import Foundation
import Combine

class SettingsViewModel: ObservableObject {
    @Published var playerName: String = ""
    @Published var gameTime: Double = 60
    @Published var maxBubbles: Double = 15
}



