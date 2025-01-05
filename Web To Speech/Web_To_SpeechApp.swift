//
//  Web_To_SpeechApp.swift
//  Web To Speech
//
//  Created by Jake Bromberg on 1/2/25.
//

import SwiftUI
import AppIntents
import Web_To_Speech_Shortcut

@main
struct Web_To_SpeechApp: App {
    init() {
        AppDependencyManager.shared.add(dependency: WebToSpeechShortcut())
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
