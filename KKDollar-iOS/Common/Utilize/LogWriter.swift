//
//  LogWriter.swift
//  BaccaratKit
//
//  Created by iOSBhadresh on 16/01/25.
//

import Foundation

class LogWriter {
    static let shared = LogWriter()
    private let logFileName = "application.log" // This is for testing purpose behavior of app status for socket connection issue
    private var logFilePath: URL?
    private let isEnableLogWrite: Bool = true
    
    init() {
        // Locate the documents directory and set the log file path
        if let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            logFilePath = documentsDirectory.appendingPathComponent(logFileName)
            
            // Create the log file if it doesn't exist
            if let path = logFilePath {
                if isEnableLogWrite {
                    if FileManager.default.fileExists(atPath: path.path) == false {
                        FileManager.default.createFile(atPath: path.path, contents: nil, attributes: nil)
                    }
                } else {
                    // remove log file
                    if FileManager.default.fileExists(atPath: path.path) {
                        do {
                            try FileManager.default.removeItem(at: path)
                            print("Log file removed: \(path.path)")
                        } catch {
                            print("Error removing log file: \(error)")
                        }
                    }
                }
            }
        }
    }
    
    /// Write a log message to the file
    func log(_ message: String) {
        guard let logFilePath = logFilePath else {
            print("Log file path is not available.")
            return
        }
        
//        let timestamp = Date().description // Add a timestamp to the log
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss zzz" // Include time zone
        formatter.timeZone = TimeZone.current // System's time zone
        let timestamp = formatter.string(from: Date())
        
        let logMessage = "[\(timestamp)] \(message)"
        if isEnableLogWrite == false {
            return
        } else {
            print("xxxxxYY \(logMessage)")
        }
        if let fileHandle = try? FileHandle(forWritingTo: logFilePath) {
            fileHandle.seekToEndOfFile()
            if let data = logMessage.data(using: .utf8) {
                fileHandle.write(data)
            }
            fileHandle.closeFile()
        } else {
            print("Failed to open log file for writing.")
        }
    }
    
    /// Read all logs from the file
    func readLogs() -> String? {
        guard let logFilePath = logFilePath else {
            return nil
        }
        
        return try? String(contentsOf: logFilePath)
    }
    
    func printTableName(jsonString:String) -> String {
        if let jsonData = jsonString.data(using: .utf8) {
            do {
                if let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any] {
                    if let data = jsonObject["data"] as? [String: Any] {
                        if let tableNo = data["tableNo"] as? String {
                            return tableNo // Output: mb501
                        }
                    }
                    return ""
                }
            } catch {
//                print("Error decoding JSON:", error)
            }
        }
        return ""
    }
    
    func printGroupNoFromUrl(urlString: String) -> String {
        if let urlComponents = URLComponents(string: urlString) {
            if let queryItems = urlComponents.queryItems {
                if let groupNo = queryItems.first(where: { $0.name == "groupNo" })?.value {
                    return(groupNo) // Output: 1-101-mb810-16
                }
            }
        }
        return "\(urlString)"
    }
}
