//
//  Web_To_Speech_Shortcut.swift
//  Web To Speech Shortcut
//
//  Created by Jake Bromberg on 1/1/25.
//

import AppIntents
import AVFoundation
import Foundation
import SwiftSoup
import CryptoKit

class Box<T> {
    var value: T
    
    init(value: T) {
        self.value = value
    }
}

public struct WebToSpeechShortcut: AudioPlaybackIntent {
    public init() {
//        input = URL.init(string: "https://www.google.com")!
    }
    
    public static var title: LocalizedStringResource { "Export as Spoken Article" }
    
    @Parameter(title: "Input")
    public var input: URL
    
    static var count = Box(value: 0)

    public func perform() async throws -> some ReturnsValue<IntentFile> {
//        let url = URL(string: "https://daringfireball.net/linked/2025/01/03/one-million-dollars")!
        
        do {
            var urlComponents = URLComponents()
            urlComponents.scheme = "http"
//            urlComponents.host = "127.0.0.1"
            urlComponents.host = "1316-97-113-191-85.ngrok-free.app"
            urlComponents.port = 8080
            urlComponents.path = "/process"
            urlComponents.queryItems = [URLQueryItem(name: "url", value: input.absoluteString)]
//            var serverURL = URL(string: "https://6f96-97-113-191-85.ngrok-free.app/process")!

//            var req = URLRequest(url: serverURL)
            var req = URLRequest(url: urlComponents.url!)
            req.addValue("hello", forHTTPHeaderField: "ngrok-skip-browser-warning")
            
            let (data, response) = try await URLSession.shared.data(for: req)
            
//            let asset = AVURLAsset(url: urlComponents.url!)
            let player = AVPlayer(url: urlComponents.url!)
            player.play()
            
            let text = String(data: data, encoding: .utf8)

            print(text)
            print(response)
            let fileURL = write(data: data)
//
            let file = IntentFile(fileURL: fileURL)
//            let file = IntentFile(
//                data: data,
//                filename: "\(input.hashValue).m4a",
//                type: .audio
//            )
            print(file)
            print(file.fileURL)
            return .result(value: file)
        } catch {
            print(error)
            throw error
        }
    }
        
    func write(data: Data) -> URL {
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileName = stableHash(for: input.absoluteString)
        let url = tempDirectory.appendingPathComponent("\(fileName).m4a")
        FileManager.default.createFile(atPath: url.path, contents: data, attributes: nil)
        print(url.path())
        return url
    }
    
    func stableHash(for string: String) -> String {
        let data = Data(string.utf8)
        let hashed = SHA256.hash(data: data)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }
    
//    public func perform() async throws -> some ReturnsValue<IntentFile> {
//        let result = try await TTSWriter().synthesizeSpeech(text: "something")
//        
//        let tempDirectory = FileManager.default.temporaryDirectory
//        let url = tempDirectory.appendingPathComponent("temp.aiff")
//        print("outputURL \(url)")
//        do {
//            try writeBufferAsAIFF(result, to: url)
//        } catch {
//            throw error
//        }
//        
//        let file = IntentFile.init(fileURL: url)
//        return .result(value: file)
//    }
    
    func writeBufferAsAIFF(_ pcmBuffer: AVAudioPCMBuffer, to outputURL: URL) throws {
        // Create the AVAudioFile with the settings
        let outFile: AVAudioFile = try AVAudioFile(
            forWriting: outputURL,
            settings: pcmBuffer.format.settings,
            commonFormat: pcmBuffer.format.commonFormat,
            interleaved: pcmBuffer.format.isInterleaved
        )
        
        // 3) Write the PCM buffer into the file
        
        do {
            try outFile.write(from: pcmBuffer)
        } catch {
            print(error)
            throw error
        }
    }
}
