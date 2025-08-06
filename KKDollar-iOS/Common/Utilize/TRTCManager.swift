//
//  TRTCManagerKK.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 26/06/25.
//

import Foundation
import UIKit
import TXLiteAVSDK_TRTC

enum TRTCConnectionStatus: Equatable {
    case connecting
    case connected
    case reconnecting
    case disconnected
    case failed(Error?)
    
    static func == (lhs: TRTCConnectionStatus, rhs: TRTCConnectionStatus) -> Bool {
        switch (lhs, rhs) {
        case (.connecting, .connecting),
             (.connected, .connected),
             (.reconnecting, .reconnecting),
             (.disconnected, .disconnected):
            return true
        case let (.failed(lhsError), .failed(rhsError)):
            return lhsError?.localizedDescription == rhsError?.localizedDescription
        default:
            return false
        }
    }
}

// Enum to track different network qualities
enum NetworkQuality: Comparable {
    case excellent
    case good
    case poor
    case bad
    case unknown
    
    // Implement the required comparison operator for Comparable
    static func <(lhs: NetworkQuality, rhs: NetworkQuality) -> Bool {
        switch (lhs, rhs) {
        case (.excellent, .excellent), (.good, .good), (.poor, .poor), (.bad, .bad), (.unknown, .unknown):
            return false
        case (.excellent, _):
            return false
        case (_, .excellent):
            return true
        case (.good, _):
            return false
        case (_, .good):
            return true
        case (.poor, _):
            return false
        case (_, .poor):
            return true
        case (.bad, _):
            return false
        case (_, .bad):
            return true
        case (.unknown, _):
            return false
        case (_, .unknown):
            return true
        }
    }
}

class TRTCManager: NSObject, TRTCCloudDelegate {
    static let shared = TRTCManager()
   private var currentSdkAppId: UInt32?
    
    private var trtcCloud: TRTCCloud!
    private var remoteView: UIView?
    private var currentUserId: String?
    private var currentRoomId: String?
    private var currentUserSig: String?
    private var completion: ((TRTCConnectionStatus) -> Void)?
    
    private var isEnteringRoom = false
    private var isConnected = false
    private var remoteUserId: String?
    
    // Completion or notification handlers (optional)
    var remoteVideoAvailableHandler: ((Bool) -> Void)?
    var videoRenderingHandler: ((Bool) -> Void)?
    var connectionStatusHandler: ((TRTCConnectionStatus) -> Void)?
    
    private var highPingCount = 0
    private let maxHighPingThreshold = 5
    private let highPingLimit = 300 // ms
    private var shouldReconnect = false

    var pingUpdateHandler: ((Int, Bool) -> Void)?
    
    private override init() {
        super.init()
        trtcCloud = TRTCCloud.sharedInstance()
        trtcCloud.addDelegate(self)
        trtcCloud.muteAllRemoteAudio(true)

        TXLiveBase.setConsoleEnabled(false) // Disable Xcode log output
//        TXLiveBase.setLogLevel(.LOG_NONE) // Set log level to none
        
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        LogWriter.shared.log("TRTCManager  override is call")
    }
    deinit {
        LogWriter.shared.log("TRTCManager  deinit is call")
        NotificationCenter.default.removeObserver(self)
    }
        
    @objc func checkInternetStatus(notification: Notification) {
        if NetworkMonitor.shared.isConnected {
            LogWriter.shared.log("TRTCManager 🌐 Internet is back. ShouldReconnect = \(shouldReconnect)")
            if shouldReconnect {
                self.reconnectToRoom()
                shouldReconnect = false
            }
        } else {
            LogWriter.shared.log("TRTCManager 🚫 Internet lost. Marking for reconnect.")
            shouldReconnect = true
        }
    }

    @objc private func appDidEnterBackground() {
        LogWriter.shared.log("TRTCManager 💤 App entered background, stopping TRTC.")
        destroy()
    }
    func enterRoom(userSig: String, roomId: String, sdkAppId: UInt32, view: UIView, completion: @escaping (TRTCConnectionStatus) -> Void) {
        self.remoteView = view
        self.completion = completion
        
        if isConnected || isEnteringRoom {
            LogWriter.shared.log("TRTCManager 🔄 first exit current room...roomId: \(currentRoomId ?? "") self.remoteView: \(self.remoteView == nil)")
            exitRoom {
                LogWriter.shared.log("TRTCManager 🔄 first exit current room...roomId: \(self.currentRoomId ?? "") self.remoteView: \(self.remoteView == nil)")
                self.startEnterRoom(userSig: userSig, roomId: roomId, sdkAppId: sdkAppId)
            }
        } else {
            startEnterRoom(userSig: userSig, roomId: roomId, sdkAppId: sdkAppId)
        }
    }
    
    private func startEnterRoom(userSig: String, roomId: String, sdkAppId: UInt32) {
        isEnteringRoom = true
        isConnected = false
        let userId = "\(UserDataManager.shared.getUserData()?.userID ?? 0)"

        if userId.count == 0 || roomId.count == 0 || sdkAppId == 0 || userSig.count == 0 {
            LogWriter.shared.log("TRTCManager 🚫 Entering room Error: userId: \(userId) roomId: \(roomId) sdkAppId:\(sdkAppId) userSig: \(userSig) userSig: \(userSig)")
            return
        }
        let params = TRTCParams()
        params.sdkAppId = sdkAppId
        params.userId = userId
        params.userSig = userSig
        params.roomId = 0
        params.strRoomId = roomId
        params.role = .audience
        
        currentUserId = userId
        currentRoomId = roomId
        currentUserSig = userSig
        currentSdkAppId = sdkAppId
        
        LogWriter.shared.log("TRTCManager 🚪 Entering room: \(roomId) as user: \(userId) roomId: \(currentRoomId ?? "")")
        // Auto adjust network quality
        let qosParam = TRTCNetworkQosParam()
        qosParam.preference = .smooth   // smoothness priority
        qosParam.controlMode = .server  // server controls quality
        trtcCloud.setNetworkQosParam(qosParam)
        
        trtcCloud.enterRoom(params, appScene: .videoCall)
        completion?(.connecting)
        // ⛔️ Mute all remote audio immediately after joining the room
        trtcCloud.muteAllRemoteAudio(true)
    }
    
    func exitRoom(_ completion: (() -> Void)? = nil) {
        guard isConnected || isEnteringRoom else {
            completion?()
            return
        }
        LogWriter.shared.log("TRTCManager 🚪 Exiting current room...roomId: \(currentRoomId ?? "")")
        
        trtcCloud.stopLocalAudio()
        trtcCloud.exitRoom()
        
        self.currentUserId = nil
        self.currentRoomId = nil
        self.isConnected = false
        self.isEnteringRoom = false
        clearAllStatus()
        completion?()
    }
    
    func destroy() {
        exitRoom()
        TRTCCloud.destroySharedInstance()
    }
    private func clearAllStatus() {
        remoteVideoAvailableHandler?(false)
        videoRenderingHandler?(false)
    }
    
    // MARK: - TRTCCloudDelegate Methods
    
    func onEnterRoom(_ result: Int) {
        isEnteringRoom = false
        isConnected = (result >= 0)
        
        if result >= 0 {
            LogWriter.shared.log("TRTCManager ✅ Entered TRTC Room roomId: \(currentRoomId ?? "") remoteView :\(self.remoteView == nil)")
            completion?(.connected)
        } else {
            LogWriter.shared.log("TRTCManager ❌ Failed to enter TRTC Room: \(result) roomId: \(currentRoomId ?? "")")
            completion?(.failed(nil))
        }
    }
    
    func onExitRoom(_ reason: Int) {
        LogWriter.shared.log("TRTCManager 👋 Exited TRTC Room with reason: \(reason) roomId: \(currentRoomId ?? "")")

        if currentUserId == nil || currentRoomId == nil {
            // User explicitly left the room (manually cleared data)
            LogWriter.shared.log("TRTCManager ✅ User exited the room normally.")
            isConnected = false
            shouldReconnect = false
            completion?(.disconnected)
            return
        }

        if reason == 0 {
            // Normal exit triggered by SDK (e.g. leaveRoom called)
            LogWriter.shared.log("TRTCManager ✅ Normal exit from TRTC room.")
            isConnected = false
            shouldReconnect = false
            completion?(.disconnected)
        } else {
            // Unexpected disconnection — possibly network or kick-off
            LogWriter.shared.log("TRTCManager ⚠️ Unexpected exit reason: \(reason). Reconnecting in 3s...")

            isConnected = false
            shouldReconnect = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                self.reconnectToRoom()
            }
        }
    }

    private func reconnectToRoom() {
        guard let roomId = currentRoomId, let sdkId = currentSdkAppId,
              let remoteView = remoteView else {
            return
        }
        
        // Assume you have userSig cached or regenerate it
        guard let userSig = currentUserSig  else {
            LogWriter.shared.log("TRTCManager ❌❌❌ userSig id nil")
            return
        }
        
        enterRoom(userSig: userSig, roomId: roomId, sdkAppId: sdkId, view: remoteView) { status in
            if status == .connected {
                LogWriter.shared.log("TRTCManager ✅ Reconnected to room successfully!")
            } else {
                LogWriter.shared.log("TRTCManager ❌ Failed to reconnect.")
            }
        }
    }
    func onUserVideoAvailable(_ userId: String, available: Bool) {
        if available {
            remoteUserId = userId // Store userId
            LogWriter.shared.log("TRTCManager 📹 Remote user \(userId) video available roomId: \(currentRoomId ?? "") remoteView:\(self.remoteView == nil)")
            
            remoteVideoAvailableHandler?(true)
            if let view = remoteView {
                trtcCloud.startRemoteView(userId, streamType: .big, view: view)
            }
        } else {
            remoteUserId = nil
            LogWriter.shared.log("TRTCManager 🛑 Remote user \(userId) video not available roomId: \(currentRoomId ?? "")")
            remoteVideoAvailableHandler?(false)
            
            trtcCloud.stopRemoteView(userId, streamType: .big)
            videoRenderingHandler?(false)
        }
    }
    
    func onConnectionLost() {
        LogWriter.shared.log("TRTCManager 🚫 Connection lost... roomId: \(currentRoomId ?? "")")
        completion?(.reconnecting)
    }
    
    func onTryToReconnect() {
        LogWriter.shared.log("TRTCManager 🔄 Trying to reconnect... roomId: \(currentRoomId ?? "")")
        completion?(.reconnecting)
    }
    
    func onConnectionRecovery() {
        LogWriter.shared.log("TRTCManager ✅ Connection recovered! roomId: \(currentRoomId ?? "")")
        completion?(.connected)
        // 🛠 Rebind remote view manually after reconnect
        if let userId = remoteUserId, let view = remoteView {
            // 🛠 Stop old remote view before rebind
            trtcCloud.stopRemoteView(userId, streamType: .big)

            // ✅ Restart pulling remote view
            trtcCloud.startRemoteView(userId, streamType: .big, view: view)

        } else {
            LogWriter.shared.log("TRTCManager 🚫 Failed to rebind remote view. \(currentRoomId ?? "---")")
        }
    }
    
    func onNetworkQuality(_ localQuality: TRTCQualityInfo, remoteQuality: [TRTCQualityInfo]) {
        //        handleNetworkQuality(localQuality, remoteQuality: remoteQuality)
    }
    func onFirstVideoFrame(_ userId: String, streamType: TRTCVideoStreamType, width: Int32, height: Int32) {
        LogWriter.shared.log("TRTCManager 🎥 First frame from \(userId) - size \(width)x\(height) roomId: \(currentRoomId ?? "")")
        videoRenderingHandler?(true)
    }
    
    func onError(_ errCode: TXLiteAVError, errMsg: String?, extInfo extraInfo: [AnyHashable: Any]?) {
        LogWriter.shared.log("TRTCManager 🚨 TRTC Error: \(errCode.rawValue) - \(errMsg ?? "Unknown") roomId: \(currentRoomId ?? "")")
        completion?(.failed(NSError(domain: "TRTCError", code: Int(errCode.rawValue), userInfo: [NSLocalizedDescriptionKey: errMsg ?? "Unknown Error"])))
        clearAllStatus()
    }
    func onStatistics(_ statistics: TRTCStatistics) {
        let ping = Int(statistics.rtt)
//        print("\(Date()) TRTCManager 📶 Current Ping: \(ping) ms")
        if ping > highPingLimit {
            highPingCount += 1
            LogWriter.shared.log("TRTCManager ⚠️ High ping detected (\(highPingCount)/\(maxHighPingThreshold))")
        } else {
            // Reset counter if ping back to good
            if highPingCount != 0 {
                LogWriter.shared.log("TRTCManager ✅ Ping back to normal, resetting counter")
            }
            highPingCount = 0
        }
        var isGoodInternet = true
        // If 3 times high ping -> poor internet
        if highPingCount >= maxHighPingThreshold {
            isGoodInternet = false // Poor internet
        }
        // Inform UI ping
        pingUpdateHandler?(ping, isGoodInternet)
    }
}

extension TRTCManager {
    // MARK: - Manage Quality of video
    private func handleNetworkQuality(_ localQuality: TRTCQualityInfo, remoteQuality: [TRTCQualityInfo]) {
        // Evaluate local quality and remote quality (you can prioritize remote, but both are important)
        let localQualityLevel = mapToNetworkQuality(localQuality.quality)
        let remoteQualityLevel = mapToNetworkQuality(remoteQuality.first?.quality ?? .unknown)
        
        // You can make a decision based on the worse quality between local and remote
        let worstQuality = localQualityLevel < remoteQualityLevel ? localQualityLevel : remoteQualityLevel
        
        switch worstQuality {
        case .excellent:
            // Excellent quality, use high resolution and audio/video
            LogWriter.shared.log("TRTCManager 🔝 Network is excellent, keeping high video/audio quality.")
        case .good:
            // Good quality, you can keep high resolution and optimize bitrates slightly
            LogWriter.shared.log("TRTCManager ➖ Network is good, slightly reducing quality for better stability.")
        case .poor:
            // Poor network quality, reduce resolution and consider audio-only mode
            LogWriter.shared.log("TRTCManager ⚠️ Network is poor, lowering video resolution and bitrate.")
        case .bad:
            // Very bad network quality, switch to audio-only mode
            LogWriter.shared.log("TRTCManager ❌ Network is bad, switching to audio-only mode.")
        case .unknown:
            // Unknown quality, fallback to a balanced approach
            LogWriter.shared.log("TRTCManager ⚖️ Network quality unknown, keeping balanced quality settings.")
        }
    }
    
    // Helper method to map network quality levels to your enum
    private func mapToNetworkQuality(_ quality: TRTCQuality) -> NetworkQuality {
        switch quality {
        case .unknown:
            return .unknown
        case .excellent:
            return .excellent
        case .good:
            return .good
        case .poor:
            return .poor
        case .bad:
            return .bad
        case .vbad:
            return .bad
        case .down:
            return .bad
        @unknown default:
            return .unknown
        }
    }
}
