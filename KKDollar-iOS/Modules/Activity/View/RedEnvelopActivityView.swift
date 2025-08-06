//
//  RedEnvelopActivityView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 18/09/24.
//

import SwiftUI

struct RedEnvelopActivityView: View {
    var activityId: Int
    var title: String
    @StateObject var viewModel = ActivityViewModel()
    @State private var buttonDisableOffTimer: Int = 5
    @State var timer: Timer?
    @AppStorage("isBlur") var isBlur: Bool = false
    @State var showActionSheet: Bool = false
    @State var showAlert: Bool = false
    @State var showRainAnimationView: Bool = false
    @State var isCountdownButtonDisable: Bool = true
    @State var isClickFinish: Bool = false
    @State var openPriceCenter: Bool = false
    @State private var dragAmount: CGPoint?
    @State private var showLoginScreen = false
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isActivityDetailsLoading {
                    RedEnvelopActivityShimmer()
                } else {
                    ScrollView(showsIndicators: false) {
                        if let data = viewModel.activityDetails {
                            VStack(alignment: .leading) {
                                CustomImageView(
                                    imageUrl: data.appListPic ?? "",
                                    placeHolder: .bannerPlaceHolder,
                                    imageSize: CGSize(width: (UIScreen.screenWidth-32), height: (UIScreen.screenWidth-32)/3),
                                    cornerRadius: Dimens.cornerRadius)
                                .frame(height: (UIScreen.screenWidth-32)/3)
                                .padding(.bottom, 10)
                                
                                CustomText(data.activityName ?? "", font: .interBold(size: 16))
                                CustomText(data.activityMainTitle ?? "", font: .interRegular(size: 16))
                                
                                VStack(alignment: .leading, spacing: 0) {
                           
                                    CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                    if let vipLevel = data.activeTemplateRule?.vipLevel {
                                        CustomText("\(mobileVipLevelRequirement.localizable) ：VIP\(vipLevel) \(mobileAboveCanParticipate.localizable)", font: .interRegular(size: 12))
                                    }
                                    let openConditionType =  data.periodType ?? -1
                                    let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                    CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                                    let spinTime = "\(Utilize.formatActivityTime(start: data.activityTimeStart ?? "", end: data.activityTimeEnd ?? ""))"
                                    CustomText(
                                        "\(mobileActivityTimeSpin.localizable): \(spinTime)",
                                        textColor: .commonText,
                                        font: .interRegular(size: 12)
                                    )
                                }.padding(.bottom, 10)
                                    .padding(.top, 10)
                                
                                ZStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 0) {
                                        VStack {
                                            VStack(spacing: 0) {
                                                ForEach(0..<viewModel.arrRedEnvelop.count, id: \.self) { i in
                                                    HStack {
                                                        VStack(alignment: .leading) {
                                                            CustomText(
                                                                "\(formatDate(dateString: viewModel.arrRedEnvelop[i].dataStr ?? ""))",
                                                                textColor: .commonText,
                                                                font: .interSemiBold(size: 12)
                                                            ).padding(.top, i == 0 ? 52 : 0)
                                                            CustomText(
                                                                mobileReceiveRedEnvelopeEveryHour.localizable,
                                                                textColor: .gray1,
                                                                font: .interRegular(size: 12)
                                                            )
                                                            .padding(.bottom, 7)
                                                            
                                                            HStack {
                                                                if let arrTimes = viewModel.arrRedEnvelop[i].times {
                                                                    ForEach(0..<(arrTimes.count), id: \.self) { timeIndex in
                                                                        
                                                                        if let timeStatus = arrTimes[timeIndex].status {
                                                                            let status = viewModel.returnTimeStatus(timeStatus)
                                                                            VStack {
                                                                                RoundedRectangle(cornerRadius: (timeStatus == 1 || timeStatus == 0) ? 5 : 2)
                                                                                    .fill((timeStatus == 1 || timeStatus == 0) ? .main : .gray)
                                                                                    .frame(width: (UIScreen.screenWidth - 96)/CGFloat(arrTimes.count),
                                                                                           height: ((timeStatus == 1 || timeStatus == 0) ? 5 : 3)
                                                                                    )
                                                                                CustomText(
                                                                                    arrTimes[timeIndex].timeStr ?? "00:00",
                                                                                    textColor: .commonText,
                                                                                    font: .interRegular(size: 12)
                                                                                )
                                                                                .padding(.top, 2)
                                                                                CustomText(
                                                                                    status.localizable,
                                                                                    textColor: .commonText,
                                                                                    font: .interRegular(size: 12)
                                                                                )
                                                                            }.frame(width: (UIScreen.screenWidth - 96)/CGFloat(arrTimes.count))
                                                                        }
                                                                    }
                                                                }
                                                            }.frame(width: UIScreen.screenWidth - 64)
                                                        }.padding(.top, 10).padding(.bottom, 10).padding(.leading, 32) .padding(.trailing, 32)
                                                        Spacer()
                                                    }.background(i % 2 == 1 ? Color.zebra2 : Color.zebra1)
                                                }
                                            }.frame(width: UIScreen.screenWidth - 32)
                                        }
                                        Spacer(minLength: 0)
                                    }
                                    .frame(width: UIScreen.screenWidth - 32)
                                    .cornerRadius(10)
                                    .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
                                    ZStack(alignment: .top) {
                                        Image(.redEnvelopHeader)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: UIScreen.screenWidth - 68, height: 80)
                                            .overlay(
                                                CustomText(
                                                    mobileReceiveRedEnvelopeEveryday.localizable,
                                                    textColor: .white,
                                                    font: .interBold(size: 12), align: .center
                                                ).frame(width: 200).offset(y: -12)
                                            )
                                            .offset(y: -35)
                                        
                                    } .frame(width: UIScreen.screenWidth - 68, height: 80)
                                }
                                .padding(.top, 26)
                                
                                CustomText("\(mobileActivityDetail.localizable):", textColor: .commonText, font: .interRegular(size: 12))
                                    .padding(.top, 10)
                                var contentText: AttributedString {
                                    let combinedNSAttributedString = NSMutableAttributedString()
                                    
                                    for nsAttrString in viewModel.description {
                                        combinedNSAttributedString.append(nsAttrString)
                                    }
                                    
                                    var result = AttributedString(combinedNSAttributedString)
                                    result.foregroundColor = .commonText
                                    return result
                                }
                                
                                Text(contentText)
                                    .multilineTextAlignment(.leading)
                            }
                        } else {
                            DataView(isEmpty: true, content: {})
                                .padding(.top, UIScreen.screenHeight/5)
                        }
                    }
                    .refreshable {
                        viewModel.getActivityDetails(activityId: activityId) {
                            
                        }
                    }
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 16)
            .padding(.horizontal, Dimens.largePadding)
            if !viewModel.isActivityDetailsLoading {
                if viewModel.activityDetails != nil {
                    if viewModel.isStartedActivity {
//                        DraggableButtonView(time: "6") {
//                            if UserDataManager.shared.isUserLoggedIn() == false {
//                                    isShowRedEnvelopIc = false
//                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                                        showLoginScreen = true
//                                    }
//                            } else {
//                                if ((viewModel.activityDetails?.redPackRain?.perRedPackCeilings ?? 0) - viewModel.envelopClickCount) == 0 {
//                                    self.isBlur = true
//                                    self.showAlert = true
//                                } else {
//                                    self.isBlur = true
//                                    self.isClickFinish = true
//                                    self.showAlert = true
//                                }
//                            }
//                        }
                    }
                }
            }
        }
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
        .background(NavigationLink("", destination: PrizeClaimView(activityId: self.activityId), isActive: $openPriceCenter).hidden())
//        .fullScreenCover(isPresented: $showActionSheet,
//                         content: {
//            RedEnvelopWinningView(
//                showCard: $showActionSheet,
//                isClicksFinish: $isClickFinish,
//                totalClicksCounts: viewModel.redEnvelopData?.perRedPackCeilings ?? 0,
//                clickCount: viewModel.envelopClickCount,
//                awardAmount: Utilize.formatToCurrency(Double(viewModel.redPackRainLotteryResultdata?.totalAward ?? 0)),
//                openRainView: $showRainAnimationView, pickAgainAction: {
//                    if isClickFinish {
//                        openPriceCenter = true
//                    } else {
//                        self.showActionSheet = false
//                        
//                        self.showRainAnimationView = true
//                    }
//                }
//            ).onAppear {
//                viewModel.rainStartingDelay = viewModel.redEnvelopData?.delayTime ?? 0
//                viewModel.redPackRainLotteryResult(activityId: activityId, timeline: viewModel.timeLine) {
//                    
//                }
//            }
//        })
//        .fullScreenCover(isPresented: $showRainAnimationView,
//                         content: {
//            RedEnvelopeRainView(showAnimationView: $showRainAnimationView,
//                                clickFinished: $isClickFinish,
//                                delayOffTime: $viewModel.rainStartingDelay,
//                                envelopOnClickAction: {
//                if viewModel.envelopClickCount >= viewModel.activityDetails?.redPackRain?.perRedPackCeilings ?? 0 {
//                    showRainAnimationView = false
//                    self.isClickFinish = true
//                    self.isBlur = true
//                    self.showActionSheet = true
//                } else {
//                    viewModel.envelopClickCount += 1
//                    viewModel.redPackRainLottery(activityId: activityId, timeline: viewModel.timeLine) {
//                    }
//                }
//            }, action: {
//                self.isBlur = true
//                self.showActionSheet = true
//                if viewModel.envelopClickCount >= viewModel.activityDetails?.redPackRain?.perRedPackCeilings ?? 0 {
//                    self.isClickFinish = true
//                    
//                } else {
//                    self.isClickFinish = false
//                }
//            }).onAppear {
//                viewModel.rainStartingDelay = viewModel.redEnvelopData?.delayTime ?? 0
//            }
//        })
        .titleNav(title: title)
        .onAppear {
            viewModel.getActivityDetails(activityId: activityId) {
                
            }
            self.startCountdown()
        }
    }
    
    func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if buttonDisableOffTimer > 0 {
                buttonDisableOffTimer -= 1
            } else {
                stopCountdown()
            }
        }
    }
    func stopCountdown() {
        timer?.invalidate()
        timer = nil
        self.isCountdownButtonDisable = false
        //        remainingTime =
    }
    func formatDate(dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = "MMM dd yyyy"
            return dateFormatter.string(from: date)
        }
        
        return "Invalid Date"
    }
}
struct DraggableButtonView: View {
    @State private var dragAmount: CGPoint = .zero
    @State private var isCountdownButtonDisable = false
    var time: String
  var isCountDownFinish: Bool
    var action: (() -> Void)
    
    var body: some View {
        GeometryReader { geo in
            let buttonWidth: CGFloat = 110
            let buttonHeight: CGFloat = 110
            
            ZStack {
                Button {
                    action()
                } label: {
                    ZStack(alignment: .center) {
                        Image(.redEnvelopIc)
                            .resizable()
                            .scaledToFit()
                            .frame(width: buttonWidth, height: buttonHeight)
                        if !isCountDownFinish {
                            VStack {
                                CustomText(mobileCountDown.localizable, textColor: .white, font: .interMedium(size: 10), lineLimit: 2, align: .center)
                                CustomText("\(time)", textColor: .white, font: .interMedium(size: 10), lineLimit: 2, align: .center)
                                    
                            }
                            .padding(.top, 5)
                            .padding(.leading, 3)
                        } else {
                            CustomText(mobilePlayNnow.localizable, textColor: .white, font: .interSemiBold(size: 10), lineLimit: 2, align: .center)
                                .padding(.top, 6)
                                .padding(.leading, 4)
                        }
//                            .frame(width: 40)
                    }
                }.id(isCountDownFinish)
                    .disabled(!isCountDownFinish)
                    .position(dragAmount == .zero
                                              ? CGPoint(x: buttonWidth/3, // Bottom leading position
                                                        y: geo.size.height - buttonHeight / 2 - 115)
                                              : dragAmount)
                .highPriorityGesture(
                    DragGesture()
                        .onChanged { value in
                            let minX = 60.0
                            let maxX = geo.size.width - 40
                            let minY = buttonHeight / 2
                            let maxY = geo.size.height - (buttonHeight / 2)
                            
                            // Apply clamping to keep the button inside the screen
                            withAnimation(.interactiveSpring(response: 0.3, dampingFraction: 0.7, blendDuration: 0.3)) {
                                self.dragAmount = CGPoint(
                                    x: min(max(value.location.x, minX), maxX),
                                    y: min(max(value.location.y, minY), maxY)
                                )
                            }
                        }
                )
                .padding(.trailing, 16)
                .padding(.bottom, 25)
                
            }
        }
    }
}

struct RedEnvelopActivityShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading) {
                ShimmerView()
                    .cornerRadius(Dimens.cornerRadius)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.bottom, 10)
                
                ShimmerView()
                    .frame(width: 190, height: 14)
                
                ShimmerView()
                    .frame(width: 190, height: 14)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 14)
                VStack(alignment: .leading, spacing: 0) {
                    VStack {
                        VStack(spacing: 0) {
                            ForEach(0..<5, id: \.self) { i in
                                HStack {
                                    VStack(alignment: .leading) {
                                        ShimmerView()
                                            .frame(width: 190, height: 16)
                                        ShimmerView()
                                            .frame(width: 260, height: 16)
                                        HStack {
                                            ForEach(0..<6, id: \.self) { timeIndex in
                                                VStack {
                                                    ShimmerView()
                                                        .frame(width: (UIScreen.screenWidth - 96)/6, height: 5)
                                                    ShimmerView()
                                                        .frame(width: (UIScreen.screenWidth - 96)/6, height: 10)
                                                        .padding(.top, 2)
                                                    ShimmerView()
                                                        .frame(width: (UIScreen.screenWidth - 96)/6, height: 10)
                                                }.frame(width: (UIScreen.screenWidth - 96)/6)
                                            }
                                        }.padding(.top, 2).frame(width: UIScreen.screenWidth - 64)
                                    }.padding(.top, 10).padding(.bottom, 10).padding(.leading, 32) .padding(.trailing, 32)
                                    Spacer()
                                }.background(i % 2 == 1 ? Color.zebra2 : Color.zebra1)
                            }
                        }.frame(width: UIScreen.screenWidth - 32)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 5)
                .frame(width: UIScreen.screenWidth - 32)
                .cornerRadius(10)
                .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
            }
            .padding(.top, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    }
}
