//
//  Web_To_Speech_Shortcut.swift
//  Web To Speech Shortcut
//
//  Created by Jake Bromberg on 1/1/25.
//

import AppIntents
import AVFoundation

class Box<T> {
    var value: T
    
    init(value: T) {
        self.value = value
    }
}

public struct WebToSpeechShortcut: AppIntent {
    public init() {
        input = URL.init(string: "https://www.google.com")!
    }
    
    public static var title: LocalizedStringResource { "Export as Spoken Article" }
    
    @Parameter(title: "Input")
    public var input: URL
    
    static var count = Box(value: 0)

    public func perform() async throws -> some ReturnsValue<IntentFile> {
        let result = try await TTSWriter().synthesizeSpeech(text: "something")
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let url = tempDirectory.appendingPathComponent("temp.aiff")
        print("outputURL \(url)")
        do {
            try writeBufferAsAIFF(result, to: url)
        } catch {
            throw error
        }
        
        let file = IntentFile.init(fileURL: url)
        return .result(value: file)
    }
    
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

