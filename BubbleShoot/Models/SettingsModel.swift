//
//  SettingsModel.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

//✔ Data container
//✔ Passed between views
//✔ Used to configure the game


//👉 This is also a pure Model
import Foundation

//struct SettingsModel{
//    let name: String
//    let time: Int
//    let maxBubbles: Int
//}
struct SettingsModel: Hashable {
    let name: String
    let time: Int
    let maxBubbles: Int
}
