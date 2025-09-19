//
//  Web_To_SpeechApp.swift
//  Web To Speech
//
//  Created by Jake Bromberg on 1/2/25.
//

import SwiftUI
import AppIntents
import Web_To_Speech_Shortcut
import AVFoundation

@main
struct Web_To_SpeechApp: App {
    let input = URL(string: "https://daringfireball.net/linked/2025/01/03/one-million-dollars")!
    
    init() {
        AppDependencyManager.shared.add(dependency: WebToSpeechShortcut())
        var urlComponents = URLComponents()
        urlComponents.scheme = "http"
        urlComponents.host = "127.0.0.1"
        urlComponents.port = 8080
        urlComponents.path = "/process"
        urlComponents.queryItems = [URLQueryItem(name: "url", value: input.absoluteString)]
//            var serverURL = URL(string: "https://6f96-97-113-191-85.ngrok-free.app/process")!

//            var req = URLRequest(url: serverURL)
        var req = URLRequest(url: urlComponents.url!)
        req.addValue("hello", forHTTPHeaderField: "ngrok-skip-browser-warning")
        
        
//        Task {
//            let _ = try await Self.perform()
//        }
    }
    
//    public static func perform() async throws -> some ReturnsValue<IntentFile> {
//        let url = URL(string: "https://daringfireball.net/linked/2025/01/03/one-million-dollars")!
//        
//        do {
////            var serverURL = URL(string: "https://127.0.0.1:8080/")!
//            var serverURL = URL(string: "https://6f96-97-113-191-85.ngrok-free.app/process")!
//            serverURL.append(queryItems: [URLQueryItem(name: "url", value: url.absoluteString)])
//
//            print(serverURL)
//
//            var req = URLRequest(url: serverURL)
//            req.addValue("hello", forHTTPHeaderField: "ngrok-skip-browser-warning")
//            
//            let (data, _) = try await URLSession.shared.data(for: req)
//            let text = String(data: data, encoding: .utf8)
//
//            print(text)
//
//            let file = IntentFile(
//                data: data,
//                filename: "\(url.hashValue).aac",
//                type: .audio
//            )
//            print(file)
//            return .result(value: file)
//        } catch {
//            print(error)
//            throw error
//        }
//    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
