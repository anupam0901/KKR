//
//  VideoLoopView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 12/08/23.
//

import SwiftUI
import AVKit

struct VideoLoopView: View {
    var videoName: String
    @State private var player = AVPlayer()
    
    var body: some View {
        ZStack {
            /// Player load in UI
            VideoPlayer(player: player) {
                // Video controls, if needed
            }
            /// -50 for safe area not showing(I have tryed with .fill and UI get distrubed when keyboard open. so just fixed for while
            .padding(-50)
            .edgesIgnoringSafeArea(.all)
            .onAppear {
                let videoURL = Bundle.main.url(forResource: videoName, withExtension: "mp4")!
                let playerItem = AVPlayerItem(url: videoURL)
                player = AVPlayer(playerItem: playerItem)
                player.isMuted = true
                
                // Enable looping
                NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: playerItem, queue: nil) { _ in
                    playerItem.seek(to: .zero, completionHandler: nil)
                    player.play()
                }
                
                // Start playing the video
                player.play()
            }
            .onDisappear {
                // Remove observer to avoid memory leaks
                NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: player.currentItem)
            }
        }
    }
}

struct VideoLoopView_Previews: PreviewProvider {
    static var previews: some View {
        VideoLoopView(videoName: "loginbg")
    }
}
