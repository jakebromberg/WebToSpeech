import Foundation
import SwiftSoup

// MARK: - Main Entry Point

// Check if a URL was passed as an argument
guard CommandLine.arguments.count > 1 else {
    print("Usage: WebTextExtractor <url>")
    exit(1)
}

let urlString = CommandLine.arguments[1]

guard let url = URL(string: urlString) else {
    print("Invalid URL: \(urlString)")
    exit(1)
}

let s = Speak(url: url)
await s.speak()

//// Fetch and extract the text (synchronously)
//let extractedText = await fetchAndExtractBodyText(url: url)
//
//guard let extractedText = extractedText else {
//    print("Failed to extract text for URL: \(urlString)")
//    exit(-1)
//}
//
//print("===== Extracted Text =====\n\(extractedText)")
//
//let documentsDirectoryURLs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
//
//// This array usually has only one item, so get the first:
//if let documentsURL = documentsDirectoryURLs.first {
//    print("Documents folder URL:", documentsURL)
//} else {
//    print("Could not find the Documents directory.")
//}
//
//let path = documentsDirectoryURLs.first!.appendingPathComponent("WebTextExtractor.aiff")
//
//
//await runCommandAndSaveOutput(executablePath: "/usr/bin/say", arguments: ["-o", path.path(), extractedText], outputFilePath: path)
//
//// MARK: - Fetch and Extract Function
//func fetchAndExtractBodyText(url: URL) async -> String? {
//    
//    var extractedText: String?
//
//    do {
//        let (data, _) = try await URLSession.shared.data(from: url)
//        guard let html = String(data: data, encoding: .utf8) else {
//            return extractedText
//        }
//        let doc = try SwiftSoup.parse(html)
//        
//        // Attempt to extract text from <article>
//        if let articleElement = try doc.select("article").last() {
//            extractedText = try articleElement.text()
//        } else if let bodyElement = doc.body() {
//            // Fallback to entire body if <article> not found
//            extractedText = try bodyElement.text()
//        }
//    } catch {
//        print(error)
//    }
//
//    return extractedText
//}
//
//func runCommandAndSaveOutput(
//    executablePath: String,
//    arguments: [String],
//    outputFilePath: URL
//) async {
//    let process = Process()
//    
//    // Create (or empty) the output file so we can open it for writing.
//    guard FileManager.default.createFile(atPath: outputFilePath.path(), contents: nil, attributes: nil) else {
//        return
//    }
//    
//    guard let fileHandle = FileHandle(forWritingAtPath: outputFilePath.path()) else {
//        print("Error: Could not open \(outputFilePath) for writing.")
//        return
//    }
//    
//    // Configure the process
//    process.executableURL = URL(fileURLWithPath: executablePath)
//    process.arguments = arguments
//    
//    // Redirect both stdout and stderr to the same file (optional)
//    process.standardOutput = fileHandle
//    process.standardError = fileHandle
//    
//    do {
//        try process.run()
//        process.waitUntilExit()
//    } catch {
//        print("Failed to run process: \(error)")
//    }
//    
//    // Close the file when done
//    fileHandle.closeFile()
//}

struct Speak {
    let url: URL
    
    func speak() async {
        // Fetch and extract the text (synchronously)
        let extractedText = await fetchAndExtractBodyText(url: url)

        guard let extractedText = extractedText else {
            print("Failed to extract text for URL: \(urlString)")
            exit(-1)
        }

        print("===== Extracted Text =====\n\(extractedText)")

        let documentsDirectoryURLs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)

        // This array usually has only one item, so get the first:
        if let documentsURL = documentsDirectoryURLs.first {
            print("Documents folder URL:", documentsURL)
        } else {
            print("Could not find the Documents directory.")
        }

        let path = documentsDirectoryURLs.first!.appendingPathComponent("WebTextExtractor.aac")

        await runCommandAndSaveOutput(executablePath: "/usr/bin/say", arguments: ["-o", path.path(), extractedText], outputFilePath: path)
    }
    
    // MARK: - Fetch and Extract Function
    func fetchAndExtractBodyText(url: URL) async -> String? {
        var extractedText: String?
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let html = String(data: data, encoding: .utf8) else {
                return extractedText
            }
            let doc = try SwiftSoup.parse(html)
            
            // Attempt to extract text from <article>
            if let articleElement = try doc.select("article").last() {
                extractedText = try articleElement.text()
            } else if let bodyElement = doc.body() {
                // Fallback to entire body if <article> not found
                extractedText = try bodyElement.text()
            }
        } catch {
            print(error)
        }
        
        return extractedText
    }
    
    func runCommandAndSaveOutput(
        executablePath: String,
        arguments: [String],
        outputFilePath: URL
    ) async {
        let process = Process()
        
        print(outputFilePath.path())
        
        // Create (or empty) the output file so we can open it for writing.
        guard FileManager.default.createFile(atPath: outputFilePath.path(), contents: nil, attributes: nil) else {
            return
        }
        
        guard let fileHandle = FileHandle(forWritingAtPath: outputFilePath.path()) else {
            print("Error: Could not open \(outputFilePath) for writing.")
            return
        }
        
        // Configure the process
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments
        
        // Redirect both stdout and stderr to the same file (optional)
        process.standardOutput = fileHandle
        process.standardError = fileHandle
        
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            print("Failed to run process: \(error)")
        }
        
        // Close the file when done
        fileHandle.closeFile()
    }
}
