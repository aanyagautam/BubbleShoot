//
//  BubbleShootApp.swift
//  BubbleShoot
//
//  Created by Devvrat Gautam on 04/01/26.
//

//1x = 290, 2x= 580, 3x= 870

//This file does NOT belong to Models / Views / ViewModels

//Role
//App entry point
//App lifecycle manager
//Decides initial/root view
//Replaces AppDelegate (UIKit)

//This is the SwiftUI App entry point. It defines the application lifecycle and sets the root view. It is not part of MVVM and lives in the App layer.

import SwiftUI

@main
struct BubbleShootApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
           
        }
    }
}


