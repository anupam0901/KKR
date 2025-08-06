//
//  WebSocketService.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 08/11/24.
//

import Foundation

class WebSocketService: ObservableObject {
    private var webSocketTask: URLSessionWebSocketTask?
    @Published var socketLobbyData: SocketUnifiedMessage?
    private var pingTimer: Timer?
    var isConnected: Bool = false
    static let shared: WebSocketService = WebSocketService()
    private init() {
        
    }
    func connect(successCallback: @escaping (MessageData) -> Void) {
        guard Reachability.isConnectedToNetwork() else {
            print("WebSocket Internet not available App: \(Date())")
            return
        }
        print("WebSocket Attempting to connect App")
        guard webSocketTask == nil else { return } // Prevent multiple connections
       let token = UserDataManager.shared.getUserLoginTokenData()?.accessToken ?? ""
        let url = URL(string: "\(Constants.redEnvelopSocketUrl)?merchantCode=\(Constants.merchantCode)&access_token=\(token)")!
        
        let session = URLSession(configuration: .default)
      
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        isConnected = true
        startPing() // Start sending pings to keep connection alive
        print("WebSocket connected App")
        receiveMessage(successCallback: successCallback)
    }

    func disconnect() {
        stopPing()
        isConnected = false
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil // Reset the task
        print("WebSocket disconnected App")
    }

    private func receiveMessage(successCallback: @escaping (MessageData) -> Void) {
        guard isConnected, webSocketTask != nil else {
            print("WebSocket is not connected or task is nil; stopping message receive.")
            return
        }
        webSocketTask?.receive { [weak self] result in
            guard let self = self, self.isConnected else {
                print("WebSocket disconnected during receive. App")
                return
            }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self.handleReceivedMessage(text, successCallback: successCallback)
                case .data(let data):
                    print("WebSocket binary message: \(data)")
                @unknown default:
                    print("WebSocket unknown message type")
                }
                self.receiveMessage(successCallback: successCallback) // Continue receiving messages
            case .failure(let error):
                print("WebSocket receive error App: \(error)")
                self.reconnectWithDelay(successCallback: successCallback)
            }
        }
    }

    private func reconnectWithDelay(successCallback: @escaping (MessageData) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.disconnect()
            self?.connect(successCallback: successCallback)
        }
    }

    func sendMessage(_ message: String) {
        let message = URLSessionWebSocketTask.Message.string(message)
        webSocketTask?.send(message) { error in
            if let error = error {
                print("WebSocket send error App: \(error)")
            }
        }
    }
    
    func startPing() {
        pingTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { [weak self] _ in
            self?.sendMessage("ping")
        }
    }

    func stopPing() {
        pingTimer?.invalidate()
        pingTimer = nil
    }
    
    private func handleReceivedMessage(_ jsonString: String, successCallback: @escaping (MessageData) -> Void) {
        
        if jsonString == "PONG" { return }
//        print("yyyyyyyyyyy", jsonString)

        guard let data = jsonString.data(using: .utf8) else {
            print("❌ Invalid JSON string : \(jsonString)")
            return
        }

        do {
            let header = try JSONDecoder().decode(SocketTypeHeader.self, from: data)
            
            switch header.type {
            case .redEnvelope:
                let result = try JSONDecoder().decode(RedEnvResponseWrapper.self, from: data)
                successCallback(result.data)

            case .gameData:
                struct TypeIdentifier: Decodable {
                    struct Inner: Decodable {
                        let type: SocketDataInfoType
                    }
                    let data: Inner
                }

                let typeInfo = try JSONDecoder().decode(TypeIdentifier.self, from: data)
                let subType = typeInfo.data.type

                let unified: SocketUnifiedMessage

                switch subType {
                case .tableInfo:                
                    let result = try JSONDecoder().decode(GameResponseWrapper<TableInfo>.self, from: data)
                    unified = SocketUnifiedMessage(type: .gameData, subType: subType, data: .tableInfo(result.data.data))

                case .roundResult:
                    let result = try JSONDecoder().decode(GameResponseWrapper<RoundResult>.self, from: data)
                    unified = SocketUnifiedMessage(type: .gameData, subType: subType, data: .roundResult(result.data.data))

                case .roundNum:
                    let result = try JSONDecoder().decode(GameResponseWrapper<RoundNum>.self, from: data)
                    unified = SocketUnifiedMessage(type: .gameData, subType: subType, data: .roundNum(result.data.data))

                case .unknown:
                    unified = SocketUnifiedMessage(type: .gameData, subType: subType, data: .unknown)
                }
                // For TG
                if subType == .tableInfo || subType == .roundResult || subType == .roundNum {
                    let dataToSend: [String: String] = ["socketData": jsonString]
                    NotificationCenter.default.post(name: Notification.Name(rawValue: "tableStatusUpdateNotification"), object: nil, userInfo: dataToSend)
                }
                DispatchQueue.main.async {
                    self.socketLobbyData = unified
                }
            case .unknown:
                print("⚠️ Unknown header type")
            }

        } catch {
            print("❌ Parsing error:", error)
        }
    }

}
