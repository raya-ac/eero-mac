import Foundation
import os

private let logger = Logger(subsystem: "com.eero-mac", category: "debug")
private let logPath = "/tmp/eero-debug.log"
private let logQueue = DispatchQueue(label: "com.eero-mac.log")

func debugLog(_ message: String) {
    let line = "\(Date()): \(message)\n"
    logger.info("\(message)")
    logQueue.async {
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: logPath) {
                if let handle = FileHandle(forWritingAtPath: logPath) {
                    handle.seekToEndOfFile()
                    handle.write(data)
                    handle.closeFile()
                }
            } else {
                FileManager.default.createFile(atPath: logPath, contents: data)
            }
        }
    }
}
