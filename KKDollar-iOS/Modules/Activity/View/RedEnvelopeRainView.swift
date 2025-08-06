//
//  RedEnvelopeRainView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 23/09/24.
//

import SwiftUI
struct RedEnvelopeRainView: View {
    @State private var fallingObjects = Array(0...30)
    @State private var randomOffset: [CGFloat] = Array(repeating: 0, count: 31)
    @State private var fallingOffsetY: [CGFloat] = Array(repeating: -600, count: 31)
    @State private var isAnimating: Bool = true
    @State private var isTimeOver: Bool = false
    @State private var isDelayOver: Bool = false
    @State private var showWinningCard: Bool = false
    @State private var clickOnClose: Bool = false
    @State private var isNotWinRedEnvelop: Bool = true
    @State private var isEnvelopClicked: Bool = false
    @Binding var showAnimationView: Bool
//    @Binding var clickFinished: Bool
    var activityId: Int
    var timeline: String
    @AppStorage("isBlur") var isBlur: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    let images: [ImageResource] = [.component1, .component2, .component3, .component5]
    @Binding var animationOffTime: Int
    @Binding var delayOffTime: Int
    @State var clickCount: Int
    @State var award: Double = 0.00
     var totalClicksCounts: Int
    @State var animationTimer: Timer?
    @State var delayTimer: Timer?
    var envelopOnClickAction: (() -> Void)?
    var action: ((Bool) -> Void)?
    var closeAction: ((Bool) -> Void)?
    @State private var hasFallen: [Bool] = Array(repeating: false, count: 31)
    @StateObject var activityViewModel = ActivityViewModel()
    @StateObject var homeViewModel = HomeViewModel()
    @StateObject var mainViewModel = MainViewModel()
    var timeFormatted: String {
           let minutes = animationOffTime / 60  
           let seconds = animationOffTime % 60
           return String(format: "%02dm:%02ds", minutes, seconds)
       } 
    var delayTimeFormatted: String {
           let minutes = delayOffTime / 60
           let seconds = delayOffTime % 60
           return String(format: "%02dm:%02ds", minutes, seconds)
       }
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if isDelayOver {
                    ForEach(fallingObjects.indices, id: \.self) { i in
                        FallingObjectView(imageNames: images, isEnvelopClicked: $isEnvelopClicked) {
                            isEnvelopClicked = true
                        if clickCount == 0 {
                            showAnimationView = false
                            Configuration.envelopeClickFinish = true
                            self.isBlur = true
                            self.showWinningCard = true
                        } else {
//                           
                            activityViewModel.redPackRainLottery(activityId: activityId, timeline: timeline) {
                                
                                self.award = activityViewModel.redPackRainClickData?.award ?? 0.0
                                if let amt = activityViewModel.redPackRainClickData?.award, amt > 0.0 {
                                    var dict: [String: Any] = [:]
                                    dict = [
                                        "activityId": activityId,
                                        "timeLine": timeline
                                    ]
                                    activityViewModel.getRedEnvelopRemainCount(dict: dict) { success in
                                        if success {
                                            clickCount = activityViewModel.getRedEnvelopRemainCounts?.remainingTimes ?? 0
                                            self.isBlur = true
                                            self.isNotWinRedEnvelop = false
//                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                                                
                                                self.showWinningCard = true
//                                            })
                                        } else {
                                            self.isNotWinRedEnvelop = true
                                            self.isBlur = true
                                            self.showWinningCard = true
                                        }
                                    }
                                } else {
                                    self.isNotWinRedEnvelop = true
                                    self.isBlur = true
                                    self.showWinningCard = true
                                }
                                
                            }
                        }
                    }
                    .offset(x: randomOffset[i], y: fallingOffsetY[i])
                    .onAppear {
                        randomOffset[i] = CGFloat.random(in: ((-geometry.size.width / 2) - 100)...geometry.size.width / 2) // Random X position
                        fallingOffsetY[i] = -400 // Random Y position
                        let delay = Double(i) * 0.1 // 0.1 seconds delay for each object
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            if isAnimating {
                                withAnimation(Animation.linear(duration: Double.random(in: 3...6)).repeatForever(autoreverses: false)) {
                                    fallingOffsetY[i] = geometry.size.height
                                }
                                // Mark as fallen after animation duration
                                DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
                                    hasFallen[i] = true
//                                    checkIfAllFallen(isAutoClose: true)
                                }
                            }
                        }
                    }
                }
            } else {
                VStack {
                    CustomText("\(mobileRedPackRainWillStartIn.localizable)", textColor: .white, font: .interExtraBold(size: 26))
                    CustomText("\(delayTimeFormatted)", textColor: .white, font: .interExtraBold(size: 40))
                }
            }
                VStack {
                    ZStack(alignment: .top) {
                        Image(.clouds)
                            .resizable()
                            .scaledToFill()
                            .frame(width: UIScreen.screenWidth, height: 140)
                            .clipped()
                            .ignoresSafeArea()
                        HStack {
                            Spacer()
                            if isDelayOver {
                                CustomText(timeFormatted, textColor: .white, font: .interBold(size: 24))
                                    .frame(width: 140, height: 35)
                                    .background(Capsule().fill(.main))
                                    .padding(.leading, 20)
                            }
                            Spacer()
                            Button {
                                animationTimer?.invalidate() // Stop the existing timer
                                isAnimating = false
                                showAnimationView = false
                                isBlur = false
                                clickOnClose = true
//                                closeAction?(clickOnClose)
//                                stopAnimation(isAutoClose: false) // Stop animation on button tap
                            } label: {
                                Image(.closeCard)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 32, height: 32)
                            }.padding(.trailing, 16)
                        }
                    }
                    Spacer()
                }
            }.id(isDelayOver)
            .onChange(of: isDelayOver) {_ in
                startTimer(isAutoClose: true)
            }
            .onChange(of: showWinningCard) { val in
                self.showWinningCard = val
            }
            .onAppear {
                print("clickCount", clickCount)
                print("totalClicksCounts", totalClicksCounts)
                isBlur = true
                isAnimating = true // Start the animation when the view appears
                for i in fallingObjects.indices {
                    randomOffset[i] = CGFloat.random(in: -geometry.size.width / 2...geometry.size.width / 2)
                    fallingOffsetY[i] = CGFloat.random(in: -600...(geometry.frame(in: .global).maxY + 50))
                }
                startDelayTimer()
            }
            .onDisappear {
                animationTimer?.invalidate() 
                delayTimer?.invalidate()
                delayTimer = nil
                isAnimating = false
                isBlur = false
                showAnimationView = false
              
            }
            .background(TransparentView(bgColor: isDarkMode ?  .clear : .black.opacity(0.3)))
            .overlay(
                RedEnvelopWinningView(
                    showCard: $showWinningCard,
//                    isClicksFinish: $activityViewModel.clickFinished,
                    isNotWinRedEnvelop: $isNotWinRedEnvelop, totalClicksCounts: totalClicksCounts,
                    clickCount: clickCount,
                    awardAmount: Utilize.formatToCurrency(self.award), pickAgainAction: {
                        if Configuration.envelopeClickFinish {
    //                        self.openPriceCenter = true
                        } else {
                            showWinningCard = false
                            isEnvelopClicked = false
                            showAnimationView = true
                        }
                    }, closeBtnAction: {
                        isEnvelopClicked = false
                    }
                ).onAppear {
                }
                    .id(isNotWinRedEnvelop)
            )
        }
    }
    func startDelayTimer() {
        delayTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if delayOffTime > 0 {
                delayOffTime -= 1
                print("!!!!!!!", delayOffTime)
            } else {
//                delayOffTime = 0
                delayTimer?.invalidate()
                            delayTimer = nil
                self.isDelayOver = true
               
            }
        }
    }
    func startTimer(isAutoClose: Bool) {
        
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if animationOffTime > 0 {
                animationOffTime -= 1
            } else {
                stopAnimation(isAutoClose: true)
                
            }
        }
    }

    func stopAnimation(isAutoClose: Bool) {
            animationTimer?.invalidate()
            animationTimer = nil
            isTimeOver = true
            checkIfAllFallen(isAutoClose: isAutoClose)
        }

    func checkIfAllFallen(isAutoClose: Bool) {
        if hasFallen.allSatisfy({ $0 }) {
            closeView(isAutoClose: isAutoClose)
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now()) {
                checkIfAllFallen(isAutoClose: isAutoClose)
            }
        }
    }
    func closeView(isAutoClose: Bool) {
        withAnimation {
            if animationTimer == nil && !clickOnClose {
                action?(true)
            }
//            if clickOnClose {
//                clickOnClose = false
//            }
            isAnimating = false
            showAnimationView = false
            animationTimer?.invalidate()
        }
    }
}

struct FallingObjectView: View {
    var imageNames: [ImageResource]
    @Binding var isEnvelopClicked: Bool
    @State var selectedImage: ImageResource = .component3
    @State var randomRotationAngle: Double = 0
    @State var randomAxis: (
        x: CGFloat,
        y: CGFloat,
        z: CGFloat) = (x: 1, y: 0, z: 0)
    var randomRotationSpeed: Double = Double.random(in: 3...8)
    var initialRotationAngle: Double = Double.random(in: 0...360)
    var envelopOnClickAction: (() -> Void)?

    var body: some View {
        Image(selectedImage)
            .resizable()
            .frame(width: selectedImage == .component3 ? 100 : 50, height: selectedImage == .component3 ? 100 : 50)
            .rotation3DEffect(.degrees(randomRotationAngle), axis: (x: randomAxis.x, y: randomAxis.y, z: randomAxis.z))
            .onAppear {
                selectedImage = imageNames.randomElement() ?? .component3
                
                // Randomize the axis of rotation
                randomAxis = (x: CGFloat.random(in: -1...1), y: CGFloat.random(in: -1...1), z: CGFloat.random(in: -1...1))
                
                // Start with a random initial angle
                randomRotationAngle = initialRotationAngle
                
                // Start a timer for continuous 3D rotation with a random speed
                Timer.scheduledTimer(withTimeInterval: randomRotationSpeed / 360, repeats: true) { _ in
                    withAnimation(.linear(duration: randomRotationSpeed / 360)) {
                        randomRotationAngle += 1
                    }
                }
            }
            .onTapGesture {
                // Call the API only if the selected image is component3 or component5
                
                if selectedImage == .component3 || selectedImage == .component5 {
                   if !isEnvelopClicked {
                        envelopOnClickAction?()
                    }
                }
            }
    }
}
