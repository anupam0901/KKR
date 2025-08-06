//
//  CountdownProgressView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/10/25.
//
import SwiftUI

struct CountdownProgressView: View {
    @Binding var status: Int32
    @ObservedObject var timerObject: TimerObject
    @Binding var duration: Int32
    //  @State private var remainingTime = 30
    @State private var timerProgress: CGFloat = 1.0
    //  @State private var timer: Timer?
    @State private var currentPhase: GamePhase = .none
    let circleSize: CGFloat = 50
    var totalWidth: CGFloat { circleSize * 2.5 }
    var textBgHeight: CGFloat { circleSize * 0.4 }
    var barWidth: CGFloat { circleSize * 1.2 }
    var barHeight: CGFloat { circleSize * 0.2 }
    
    var body: some View {
        let frameSize: CGSize = {
            if currentPhase == .opening || currentPhase == .settlement {
                return CGSize(width: 150, height: 20)
            } else {
                return CGSize(width: totalWidth, height: circleSize)
            }
        }()
        ZStack(alignment: .topLeading) {
            if currentPhase == .opening || currentPhase == .settlement {
                rectView
            } else if currentPhase == .startBetting || currentPhase == .shuffling {
                timerBarView
                    .offset(x: circleSize, y: textBgHeight * 0.5)
                titleView
                    .offset(x: circleSize * 0.5, y: 0)
                
                circleView
                    .offset(x: 0, y: 0)
            }
        }
        .frame(width: frameSize.width, height: frameSize.height)
        .onAppear {
            setupCurrentPhase(status: status)
        }
        .onChange(of: status) { newStatus in
            print("CountdownProgressView new status:", newStatus)
            var statusTemp = newStatus
            if newStatus == 1,
               timerObject.value == 0 {
                statusTemp = 2
            }
            setupCurrentPhase(status: statusTemp)
        }
        .onChange(of: timerObject.value) { remainingTime in
            if remainingTime < 6 && status == 1 && AudioManager.player?.isPlaying == false {
                GameAudioVM.shared.playAudio(audioType: .sound, sound: .countdown, voice: nil, addInQueue: true)
            }
                
            timerProgress = CGFloat(remainingTime) / CGFloat(duration)
            if timerObject.value < 1 && status == 1 {
                setupCurrentPhase(status: 2)
            }
        }
    }
    
    // MARK: - Subviews
    
    var circleView: some View {
        let config = phaseConfig(for: currentPhase)
        
        return ZStack {
            Circle()
                .fill(Color.white)
            
            Circle()
                .fill(
                    LinearGradient(stops: [
                        .init(color: config.color1, location: 0),
                        .init(color: config.color2, location: 0.6)
                    ], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: circleSize * 0.84, height: circleSize * 0.84)
            
            if currentPhase == .startBetting {
                
                CustomText("\(Utilize.timeFormatted(timerObject.value))",
                           textColor: .white,
                           font: .interBold(size: circleSize * 0.36))
            } else if currentPhase == .shuffling {
                Image(.shuffing)
                    .resizable()
                    .scaledToFit()
                    .frame(width: circleSize * 0.48, height: circleSize * 0.48)
            }
        }
        .frame(width: circleSize, height: circleSize)
    }
    var rectView: some View {
        return ZStack {
            Image(currentPhase == .opening ? .openingBG : .sattlementBg)
                .resizable()
                .scaledToFit()
            let title = currentPhase == .opening ? "Opening".localizable : "Settlement".localizable
            CustomText(title, textColor: .white, font: .interBold(size: 10))
        }
    }
    
    var titleView: some View {
        let config = phaseConfig(for: currentPhase)
        
        return ZStack {
            config.textBg
                .cornerRadius(30, corners: [.topRight, .bottomRight])
            
            CustomText(currentPhase.rawValue,
                       textColor: config.color2,
                       font: .interBold(size: textBgHeight * 0.5))
            .padding(.leading, circleSize * 0.5)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: circleSize * 2, height: textBgHeight)
    }
    
    var timerBarView: some View {
        let config = phaseConfig(for: currentPhase)
        
        return ZStack(alignment: .trailing) {
            LinearGradient(
                gradient: Gradient(colors: currentPhase == .startBetting
                                   ? [Color(hex: "FF0000"), Color(hex: "FF0000"), Color(hex: "FF0000"), Color(hex: "850202")]
                                   : [config.color1, config.color1, config.color1, config.color2]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: barWidth, height: textBgHeight)
            .cornerRadius(30, corners: [.topRight, .bottomRight])
            
            if currentPhase == .startBetting {
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "28DB26"), Color(hex: "28DB26"), Color(hex: "28DB26"), Color(hex: "057004")]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: barWidth, height: textBgHeight)
                .mask(
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle()
                            .frame(width: barWidth * timerProgress)
                    }
                )
                .cornerRadius(30, corners: [.topRight, .bottomRight])
            }
        }
        .frame(width: barWidth, height: textBgHeight)
    }
    
    // MARK: - Logic
    
    @MainActor
    func setupCurrentPhase(status: Int32) {
        switch status {
        case 0:
            currentPhase = .shuffling
        case 1:
            currentPhase = .startBetting
        case 2:
            currentPhase = .opening
            delayResetPhase()
        case 4, -1:
            currentPhase = .settlement
            delayResetPhase()
        default:
            currentPhase = .none
        }
    }
    @MainActor
    func delayResetPhase() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation {
                currentPhase = .none
            }
        }
    }
    func phaseConfig(for phase: GamePhase) -> PhaseConfig {
        switch phase {
        case .startBetting:
            return PhaseConfig(
                phase: .startBetting,
                duration: timerObject.value,
                color1: Color(hex: "28DB26"),
                color2: Color(hex: "057004"),
                textBg: Color(hex: "D5FBC4")
            )
        case .shuffling:
            return PhaseConfig(
                phase: .shuffling,
                duration: timerObject.value,
                color1: Color(hex: "198BF2"),
                color2: Color(hex: "044A8A"),
                textBg: Color(hex: "D2EAFF")
            )
        case .opening, .settlement:
            return PhaseConfig(
                phase: phase,
                duration: timerObject.value,
                color1: Color(hex: "198BF2"),
                color2: Color(hex: "044A8A"),
                textBg: Color(hex: "D2EAFF")
            )
        case .none:
            return PhaseConfig(
                phase: phase,
                duration: timerObject.value,
                color1: Color(hex: "198BF2"),
                color2: Color(hex: "044A8A"),
                textBg: Color(hex: "D2EAFF")
                )
        }
    }
}

// MARK: - Supporting Types

enum GamePhase: String {
    case startBetting = "Start Betting"
    case opening = "Opening"
    case shuffling = "Shuffling"
    case settlement = "Settlement"
    case none = "none"
}

struct PhaseConfig {
    let phase: GamePhase
    let duration: Int
    let color1: Color
    let color2: Color
    let textBg: Color
}
