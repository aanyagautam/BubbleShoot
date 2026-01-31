//
//  GameModel.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//


//✔ Represents game data
//✔ No UI logic
//✔ No business logic


//👉 This is a pure Model
import SwiftUI

struct Bubble: Identifiable {
    var id = UUID() // Changed from 'let' to 'var'
    var x: CGFloat
    var y: CGFloat
    var color: Color
    var size: CGFloat
    var points: Int
    var row: Int = 0
    var col: Int = 0
}
