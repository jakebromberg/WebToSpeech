//
//  TTS.swift
//  WebToSpeech
//
//  Created by Jake Bromberg on 1/1/25.
//

import Foundation
import AVFoundation

struct WebToSpeechError: Error & ExpressibleByStringLiteral {
    typealias StringLiteralType = String
    
    let domain = "com.funlandresearch.WebToSpeech"
    let description: String
    
    static let unknownBufferType: Self = "unknownBufferType"
    static let multipleInvocations: Self = "multipleInvocations"
    
    var debugDescription: String {
        description
    }
    
    init(stringLiteral description: String) {
        self.description = description
    }
}

class TTSWriter {
    private let synthesizer = SpeechSynthesizer()
    
    func synthesizeSpeech(text: String) async throws -> AVAudioPCMBuffer {
        return try await synthesizer.synthesizeSpeech(from: "hello there")
    }
}

class SpeechSynthesizer: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private var accumulatedBuffers: [AVAudioPCMBuffer] = []

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    let group = DispatchGroup()

    func synthesizeSpeech(from text: String) async throws -> AVAudioPCMBuffer {
        let utterance = AVSpeechUtterance(string: text)
        print(AVSpeechSynthesisVoice.speechVoices())
//        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")

        group.enter()
        
        synthesizer.write(utterance) { [weak self] buffer in
            guard let self = self else { return }

            if let audioBuffer = buffer as? AVAudioPCMBuffer {
                self.accumulatedBuffers.append(audioBuffer)
            }
        }
        
        group.wait()
        
        guard let accumulatedBuffers = accumulatedBuffers as? [AVAudioPCMBuffer] else {
            throw WebToSpeechError.unknownBufferType
        }
        
        guard let bufffer = concatenate(buffers: accumulatedBuffers) else {
            throw WebToSpeechError.unknownBufferType
        }
        
        return bufffer
    }

    // Delegate method to detect when synthesis is complete
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        group.leave()
    }

    private func processBuffers(_ buffers: [AVAudioBuffer]) {
        // Process the buffers (e.g., save to file, playback, etc.)
        print("Processing \(buffers.count) buffers.")
    }
    
    func concatenate(buffers: [AVAudioPCMBuffer]) -> AVAudioPCMBuffer? {
        // Ensure there is at least one buffer
        guard let firstBuffer = buffers.first else { return nil }
        
        // Verify all buffers have the same format
        let format = firstBuffer.format
        for buffer in buffers {
            if buffer.format != format {
                print("Buffers have differing formats; cannot concatenate.")
                return nil
            }
        }
        
        // Calculate the total frame length
        let totalFrameLength = buffers.reduce(0) { $0 + $1.frameLength }
        
        // Create a new buffer with the combined frame capacity
        guard let combinedBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: totalFrameLength) else {
            print("Failed to create combined buffer.")
            return nil
        }
        combinedBuffer.frameLength = totalFrameLength
        
        // Copy data from each buffer into the combined buffer
        var currentFramePosition: AVAudioFrameCount = 0
        let channelCount = Int(format.channelCount)
        
        for buffer in buffers {
            let frameLength = buffer.frameLength
            
            for channel in 0..<channelCount {
                if let sourceData = buffer.floatChannelData?[channel],
                   let destinationData = combinedBuffer.floatChannelData?[channel] {
                    // Calculate the destination pointer offset
                    let destinationPointer = destinationData.advanced(by: Int(currentFramePosition))
                    // Copy the data
                    destinationPointer.update(from: sourceData, count: Int(frameLength))
                }
            }
            
            currentFramePosition += frameLength
        }
        
        return combinedBuffer
    }
}

extension AVSpeechSynthesizer {
    enum Result<T> {
        case success(T)
        case failure(Error)
    }
    
    func write(_ utterance: AVSpeechUtterance) async throws -> AVAudioPCMBuffer {
        var result: Result<AVAudioPCMBuffer> = .failure(WebToSpeechError.unknownBufferType)
        
        let semaphore = DispatchSemaphore(value: 0)
        
        self.write(utterance) { buffer in
            print(buffer)
            switch buffer {
            case let pcmBuffer as AVAudioPCMBuffer:
                // -- We have PCM audio data to write out --
                result = .success(pcmBuffer)
            default:
                // Could be other non-PCM buffers or boundary types
                result = .failure(WebToSpeechError.unknownBufferType)
            }
            
            semaphore.signal()
        }
        
        semaphore.wait()
        
        switch result {
        case .success(let buffer):
            return buffer
        case .failure(let error):
            throw error
        }
    }
}
