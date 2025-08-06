//
//  TGWSProtoBufClient.swift
//  iOSProDemo
//
//  Created by iOSBhadresh on 23/06/25.
//
import Foundation
import SwiftProtobuf

// MARK: - WebSocket ProtoBuf Client
class TGWSProtoBufClient: NSObject, ObservableObject {
    static let shared = TGWSProtoBufClient()
    private let frameBuffer = ProtobufSocketFrameBuffer()

    private var reconnectAttempts = 0
    private var maxReconnectAttempts = 5
    private override init() {}
    
    private var url: URL?
    private var session: URLSession?
    private var webSocketTask: URLSessionWebSocketTask?
    private var pingTimer: Timer?
    private var isManuallyDisconnected = false
    private let socketWorkQueue = DispatchQueue(label: "ws.protobuf.buffer")
    private let queue = DispatchQueue(label: "socket.queue")
    private var handlers: [String: (WsRequestType, (PBServerResponse.OneOf_Payload) -> Void)] = [:]
    
    // MARK: - default configuration URL
    private func protobugDefaultUrl() -> URL? {
        let betWs = Constants.ProtoBufWSUrl.tgSocketHome
        guard let language = Configuration.selectedLanguage?.languageCode  else {
            LogWriter.shared.log("Language code not found")
            return nil
        }
        
        let finalWsUrl = betWs.appending("language", value: language)
            .appending("merchantId", value: "\(UserDataManager.shared.merchantId)")
            .appending("merchantCurrency", value: UserPreference.shared.getUserCurrencyCode())
        return finalWsUrl
    }
    
    // MARK: - Configure WebSocket URL
    private func configure(url: URL) {
        let raw = url.absoluteString
        guard let encodedURL = URL(string: raw.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!) else {
            fatalError("Invalid WebSocket URL")
        }
        self.url = encodedURL
    }
    
    private func attemptReconnect() {
        guard !isManuallyDisconnected else { return }
        if isMaxReconnectAttemptsFinish() {
            print("⛔️ WSProto Reconnect limit reached. Not retrying.", reconnectAttempts)
            Task { @MainActor in
                TGDataRepository.shared.updateAutoConnectLimitReachedStatus(isMaxReconnectAttemptsFinish())
            }
            return
        }
        reconnectAttempts += 1
        print("🔁 WSProto Attempting Reconnect in 3 seconds... (Attempt \(reconnectAttempts)/\(maxReconnectAttempts))")
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.connectWSSocket()
        }
    }
    func resetReconnectAttempts() {
        reconnectAttempts = 0
        attemptReconnect()
        Task { @MainActor in
            TGDataRepository.shared.updateAutoConnectLimitReachedStatus(isMaxReconnectAttemptsFinish())
        }
    }
    private func isMaxReconnectAttemptsFinish() -> Bool {
        return reconnectAttempts >= maxReconnectAttempts
    }
    private func receiveMessage() {
        guard let task = webSocketTask else {
            LogWriter.shared.log("❌ WSProto receive Message: webSocketTask is nil")
            return
        }
        task.receive { [weak self] result in
            switch result {
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.pingTimer?.invalidate()
                }
                let nsError = error as NSError
                if nsError.code != 57 && !(self?.isManuallyDisconnected ?? false) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self?.attemptReconnect()
                    }
                }
            case .success(let message):
                switch message {
                case .data(let data):
                    self?.handleDataWsProtobuf(data)
                case .string(let text):
                    LogWriter.shared.log("WSProto Received string: \(text)")
                @unknown default:
                    LogWriter.shared.log("WSProto Unknown message type")
                }
                self?.receiveMessage()
            }
        }
    }
    // MARK: - Public Request
    private func startWsPing() {
        pingTimer?.invalidate()

        // Optional: delay start if you want to let the connection settle
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self = self else { return }
            self.pingTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                var ping = PBPing()
                ping.timestamp = Int64(Date().timeIntervalSince1970 * 1000)
                self.sendMessage(type: .ping, message: ping)
            }
        }
    }

    // And on disconnect:
    private func stopWsPing() {
        pingTimer?.invalidate()
        pingTimer = nil
    }
}
// MARK: - Public methods
extension TGWSProtoBufClient {
    // MARK: - Connect WebSocket( Do not pass URL until url is different or pass something in API endpoint)
    func connectWSSocket(url: URL? = TGWSProtoBufClient.shared.protobugDefaultUrl(), reconnect: Bool = false) {
        guard let url = url else {
            LogWriter.shared.log("WSProto Error - URL not set. Call configure(url:) before start()")
            return
        }
        // Check if already connected to the same URL
        if reconnect == false, let currentTask = webSocketTask,
           currentTask.state == .running,
           currentTask.originalRequest?.url == url {
            LogWriter.shared.log("WSProto already connected to \(url.absoluteString), skipping reconnect.")
            return
        }
        
        isManuallyDisconnected = false
        wSProtoDisConnect(manual: false)
        
        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = [
            "Sec-WebSocket-Extensions": ""
        ]
        Task { @MainActor in
            TGDataRepository.shared.updateConnectionStatus(.connecting)
        }
        
        let request = URLRequest(url: url)
        session = URLSession(configuration: config, delegate: self, delegateQueue: OperationQueue())
        webSocketTask = session?.webSocketTask(with: request)
        webSocketTask?.resume()
        LogWriter.shared.log("WSProto Connecting to \(url.absoluteString)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.receiveMessage()
        }
    }
    
    // MARK: - Stop WebSocket
    func wSProtoDisConnect (manual: Bool = true) {
        Task { @MainActor in
            TGDataRepository.shared.updateConnectionStatus(.disconnected)
        }
        isManuallyDisconnected = manual
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        session?.invalidateAndCancel()
        session = nil
        pingTimer?.invalidate()
        LogWriter.shared.log("❌❌❌WSProto WebSocket connection closed. Manual: \(manual)")
    }
    // MARK: - Timestamp Helper
    func getSystemTimeStamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        formatter.timeZone = .current
        return formatter.string(from: Date())
    }
    
    // MARK: - Send Generic Request
    func sendMessage<T: SwiftProtobuf.Message>(
        type: WsRequestType,
        message: T,
        onResponse: ((PBServerResponse.OneOf_Payload) -> Void)? = nil) {
            Task {
                guard Reachability.isConnectedToNetwork() else {
                    LogWriter.shared.log("WebSocket Internet not available App: \(Date())")
                    return
                }
                
                let requestID = "iOS" + UUID().uuidString
                if let onResponse = onResponse {
                    queue.sync {
                        handlers[requestID] = (type, onResponse)
                    }
                }
                var wrapper = PBClientRequest()
                wrapper.type = type.rawValue
                wrapper.requestID = requestID
                switch type {
                case .ping:
                    if let ping = message as? PBPing { wrapper.ping = ping }
                case .placeBet:
                    if let placeBet = message as? PBPlaceBetRequest { wrapper.placeBet = placeBet }
                case .tableList:
                    if let tableList = message as? PBTableListRequest { wrapper.tableList = tableList }
                case .currencyList:
                    if let currencyList = message as? PBTableCurrencyListRequest { wrapper.tableCurrencyList = currencyList }
                case .login:
                    if let login = message as? PBLoginRequest { wrapper.login = login }
                case .userBalance:
                    if let userBalance = message as? PBUserBalanceRequest { wrapper.userBalance = userBalance }
                case .language:
                    if let language = message as? PBLangaugeRequest { wrapper.language = language }
                case .userSignature:
                    if let userSignature = message as? PBUserSignatureRequest { wrapper.userSinature = userSignature }
                case .getChips:
                    if let getChips = message as? PBChipRequest { wrapper.getChips = getChips}
                case .saveChips:
                    if let saveChips = message as? PBSaveChipsRequest { wrapper.saveChips = saveChips }
                case .limitDetails:
                    if let limitDetails = message as? PBGameLimitDetailsRequest { wrapper.gameLimitDetails = limitDetails }
                case .userPreference:
                    if let userPreference = message as? PBUserPreferenceRequest { wrapper.userPreference = userPreference }
                case .savePreference:
                    if let savePreference = message as? PBSaveUserPreferenceRequest { wrapper.saveUserPreference = savePreference }
                case .tableGroup:
                    if let tableGroup = message as? PBTableGroupRequest { wrapper.tableGroup = tableGroup }
                case .exitTable:
                    if let exitTable = message as? PBExitTableRequest { wrapper.exitTable = exitTable }
                case .tableBetInfo:
                    if let tableBetInfo = message as? PBTableBetInfoRequest { wrapper.tableBetInfo = tableBetInfo }
                }
                sendWithWrapper(protobuf: wrapper)
                LogWriter.shared.log("WSProto Request sent ✅ type= \(wrapper.type) requestID= \(wrapper.requestID)")
            }
        }
    
    private func sendWithWrapper(protobuf: SwiftProtobuf.Message) {
        do {
            let payload = try protobuf.serializedDelimitedData() // <-- Always use delimited!
            let mirror = Mirror(reflecting: protobuf)
            let typeString = mirror.children.first(where: { $0.label == "type" })?.value as? String ?? "unknown"

            // --- Defensive: Check socket state ---
            guard let ws = webSocketTask else {
                LogWriter.shared.log("WSProto ❌ sendWithWrapper: webSocketTask is nil for type [\(typeString)]")
                return
            }
            guard ws.state == .running else {
                LogWriter.shared.log("WSProto ❌ sendWithWrapper: webSocketTask is not running for type [\(typeString)], state: \(ws.state.rawValue)")
                return
            }

            // --- Defensive: Check message data ---
            if payload.count == 0 {
                LogWriter.shared.log("WSProto ⚠️ Not sending empty message for type [\(typeString)]")
                return
            }
            if payload.count > 2_000_000 {
                LogWriter.shared.log("WSProto ⚠️ Not sending message: size too large (\(payload.count) bytes) for type [\(typeString)]")
                return
            }

            // --- Debug: Log JSON and hex preview ---
            if typeString != "ping", let jsonString = try? protobuf.jsonString() {
                LogWriter.shared.log("WSProto 📦 Protobuf JSON: \(jsonString)")
            }
            LogWriter.shared.log("WSProto ➡️ Sending type [\(typeString)] (\(payload.count) bytes), first 16 bytes: \(payload.prefix(16).map { String(format: "%02x", $0) }.joined())")

            // --- Send the message ---
            let message = URLSessionWebSocketTask.Message.data(payload)
            ws.send(message) { error in
                if let error = error {
                    LogWriter.shared.log("WSProto ❌ Send error [\(typeString)] - \(error.localizedDescription)")
                } else if typeString != "ping" {
                    LogWriter.shared.log("WSProto ✅ Sent type [\(typeString)]")
                }
            }
        } catch {
            LogWriter.shared.log("WSProto ❌ Serialization failed: \(error.localizedDescription)")
        }
    }

}

extension TGWSProtoBufClient {
    // MARK: - Handle Protobuf Data
    private func handleDataWsProtobuf(_ data: Data) {
        socketWorkQueue.async { [weak self] in
            guard let self = self else { return }
            self.frameBuffer.append(data)
            frameProcessLoop: while let messageData = self.frameBuffer.nextFrame() {
                do {
                    let message = try PBServerResponse(serializedBytes: messageData)
                    // ---- 1. MAIN REPOSITORY UPDATE (for state/UI)
                    Task { @MainActor in
                        TGDataRepository.shared.handleSocketMessage(message)
                    }
                    // ---- 2. HANDLE REQUEST-SPECIFIC CALLBACKS
                    if let payload = message.payload {
                        let requestID = message.requestID
                        let type = message.type
                        self.queue.sync {
                            if let (_, handler) = self.handlers[requestID] {
                                handler(payload)
                                self.handlers.removeValue(forKey: requestID)
                            } else {
                                // Ignore log for push request
                                let pushRequest: [String] = [
                                    "ping", "table_info", "round_result", "round_num",
                                    "user_signature", "bet_pot", "session_expired"
                                ]
                                if pushRequest.contains(type.lowercased()) == false {
                                    LogWriter.shared.log("\(type) WSProto ℹ️ No handler for requestID: \(requestID)")
                                }
                            }
                        }
                    }
                } catch {
                    LogWriter.shared.log("🔴 Protobuf decode failed for socket message.")
                    LogWriter.shared.log("  Raw data bytes: \(Array(messageData))")
                    let hexString = messageData.map { String(format: "%02x", $0) }.joined()
                    LogWriter.shared.log("  Hex string: \(hexString)")
                    if messageData.count > 2_000_000 || messageData.count <= 0 {
                        LogWriter.shared.log("Clearing buffer due to suspected corruption.")
                        self.frameBuffer.clear()
                    }
                    break frameProcessLoop
                }
            }
        }
    }
}

// MARK: - WebSocket Delegate
extension TGWSProtoBufClient: URLSessionWebSocketDelegate {
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didOpenWithProtocol protocol: String?) {
        LogWriter.shared.log("\(getSystemTimeStamp()) ✅ WSProto Connected")
        Task { @MainActor in
            TGDataRepository.shared.updateConnectionStatus(.connected)
        }
        socketWorkQueue.async { [weak self] in
            self?.frameBuffer.clear()
            self?.frameBuffer.resetClearCount()
        }
        startWsPing()
        receiveMessage()
    }
    
    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask,
                    didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        self.stopWsPing() // Stop ping timer
        socketWorkQueue.async { [weak self] in
            self?.frameBuffer.clear()
            self?.frameBuffer.resetClearCount()
        }
        guard !isManuallyDisconnected else {
            LogWriter.shared.log("WSProto: Manual disconnect")
            return
        }
        let reasonString = reason.flatMap { String(data: $0, encoding: .utf8) } ?? "No reason"
        LogWriter.shared.log("❌ WSProto Closed: \(closeCode) - \(reasonString)")
        Task { @MainActor in
            TGDataRepository.shared.updateConnectionStatus(.disconnected)
        }
        attemptReconnect() // Auto reconnect logic
    }
}
