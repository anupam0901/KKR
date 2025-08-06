//
//  TRTCVideoViewRepresentable.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 27/06/25.
//

import Foundation
import UIKit
import SwiftUI
import Kingfisher
struct TRTCVideoView: UIViewRepresentable {
    @Binding var shouldStartTRTC: Bool
    var roomId: String
    var placeId: Int
    let userSign: PBUserSignatureResponse
    let resolutionKey: PBResolution

    class Coordinator {
        var videoView: UIView?
        var placeholderView: UIImageView?
        var lastResolutionKey: PBResolution?
        var lastRoomId: String?
        var lastUserSign: PBUserSignatureResponse?
        var isVideoLoadedFirstTime: Bool = false
        var shouldStartTRTC: Bool = false
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIView {
        print("TRTCManager roomId \(roomId) placeId \(placeId)  sdkAppId \(userSign.sdkAppID)")

        let container = UIView()
        container.backgroundColor = .black

        // Video view setup
        let videoView = UIView()
        videoView.translatesAutoresizingMaskIntoConstraints = false
        videoView.backgroundColor = .clear
        videoView.isHidden = true
        container.addSubview(videoView)

        NSLayoutConstraint.activate([
            videoView.topAnchor.constraint(equalTo: container.topAnchor),
            videoView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            videoView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            videoView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        // Placeholder using AnimatedImageView (Kingfisher)
        let placeholder = AnimatedImageView()
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        placeholder.contentMode = .scaleAspectFit
        placeholder.isHidden = false
        placeholder.autoPlayAnimatedImage = true

        container.addSubview(placeholder)

        // Prevent animation by disabling implicit animations during layout
        UIView.performWithoutAnimation {
            NSLayoutConstraint.activate([
                placeholder.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                placeholder.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: placeId == 2 ? 20 : -10),
                placeholder.widthAnchor.constraint(equalToConstant: placeId == 2 ? 80 : 60),
                placeholder.heightAnchor.constraint(equalToConstant: placeId == 2 ? 100 : 80)
            ])

            container.layoutIfNeeded() // Apply constraints immediately
        }

        // Set GIF image
        if let path = Bundle.main.path(forResource: "videoLoading", ofType: "gif") {
            let url = URL(fileURLWithPath: path)
            placeholder.kf.setImage(with: url)
        }

        // Assign views to coordinator
        context.coordinator.videoView = videoView
        context.coordinator.placeholderView = placeholder

        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard let videoView = context.coordinator.videoView else { return }

        let coordinator = context.coordinator

        // Update UI visibility based on shouldStartTRTC
        videoView.isHidden = !shouldStartTRTC
//        coordinator.placeholderView?.isHidden = shouldStartTRTC

        // If nothing important changed, return early
        let resolutionChanged = resolutionKey != coordinator.lastResolutionKey
        let roomIdChanged = roomId != coordinator.lastRoomId
        let userSigChanged = userSign.userSig != coordinator.lastUserSign?.userSig ||
                             userSign.sdkAppID != coordinator.lastUserSign?.sdkAppID
        let shouldStartChanged = shouldStartTRTC != coordinator.shouldStartTRTC

        // Skip if everything is same
        guard resolutionChanged || roomIdChanged || userSigChanged || shouldStartChanged else {
            LogWriter.shared.log("✅ TRTCManager No change detected for TRTC update (roomId: \(roomId))")
            return
        }

        // Cache new values
        coordinator.lastResolutionKey = resolutionKey
        coordinator.lastRoomId = roomId
        coordinator.lastUserSign = userSign
        coordinator.shouldStartTRTC = shouldStartTRTC

        LogWriter.shared.log("🔄 TRTCManager Detected change — Reconfiguring TRTC (roomId: \(roomId))")

        // Handle TRTC start/stop
        if shouldStartTRTC {
            TRTCManager.shared.exitRoom()
            loadRTCVideo(videoView: videoView, context: context)
        } else {
            TRTCManager.shared.exitRoom()
            coordinator.videoView?.isHidden = true
            coordinator.placeholderView?.isHidden = false
        }
    }
    
    private func loadRTCVideo(videoView: UIView, context: Context) {
        context.coordinator.isVideoLoadedFirstTime = true
        TRTCManager.shared.enterRoom(
            userSig: userSign.userSig,
            roomId: roomId, // Room id means roomName for resolution
            sdkAppId: userSign.sdkAppID,
            view: videoView
        ) { status in
            DispatchQueue.main.async {
                switch status {
                case .connecting, .reconnecting, .disconnected, .failed:
                    context.coordinator.videoView?.isHidden = true
                    context.coordinator.placeholderView?.isHidden = false
                case .connected:
                    context.coordinator.videoView?.isHidden = false
                }
            }
        }
        
        TRTCManager.shared.videoRenderingHandler = { isRendering in
            if isRendering {
                context.coordinator.placeholderView?.isHidden = true
            }
        }
    }
}
