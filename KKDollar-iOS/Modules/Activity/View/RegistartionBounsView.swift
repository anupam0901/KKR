//
//  RegistartionBounsView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 12/09/24.
//

import SwiftUI

struct RegistartionBounsView: View {
    @Environment(\.presentationMode) var presentationMode
    @State var finishedNumbers: Int = 0
    @State var openLogin: Bool = false
    var activityId: Int
    var title: String
    @StateObject var viewModel = ActivityViewModel()
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    
    var body: some View {
        ZStack {
            Color.commonBg.ignoresSafeArea()
            Image(.newHomeBackground)
                .resizable()
            VStack {
                if viewModel.isRegisterActivityLoading {
                    RegisterActivityShimmer()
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
                                
                                VStack(alignment: .leading, spacing: 0) {
                                    CustomText(data.activityName ?? "", textColor: .commonText, font: .interBold(size: 16))
                                    CustomText(data.activityMainTitle ?? "", textColor: .commonText, font: .interRegular(size: 16))
                                }
                                .padding(.bottom, 3)
                                VStack(alignment: .leading, spacing: 0) {
                                    
                                    // MARK: keep it because requirement of this is not clear
                                    let openConditionType =  data.periodType ?? -1
                                    let strActivity = openConditionType == 1 ? "\(mobileShortTermEffective.localizable)" : "\(mobileLongTermEffective.localizable)"
                                    CustomText("\(mobileActivityTime.localizable): \(strActivity)", font: .interRegular(size: 12))
                                    .padding(.bottom, 2)
                                    CustomText(
                                        "\(mobileEventPeriod.localizable): \(Utilize.formatActivityTime(start: data.activityTimeStart ?? "", end: data.activityTimeEnd ?? ""))",
                                        textColor: .commonText,
                                        font: .interRegular(size: 12)
                                    )
                                }.padding(.bottom, 5)
                                CustomText("\(mobileWhoCanParticipate.localizable) \(data.target == 0 ? mobileAllSiteMember.localizable : mobileSpecificMember.localizable)")
                                HStack(spacing: 10) {
                                    
                                    CounterView(
                                        progress: viewModel.leftProgress,
                                        total: "\(data.rechargeAndRegisterRule?.getAwardDaySumRechargeAmount ?? 0)",
                                        finishedNumbers: viewModel.isActivityStarted ?  viewModel.registerActivityCustomerInfo?.cumulativeEffectiveFlow ?? 0.00 : 0,
                                        text: mobileTodayTurnover.localizable
                                    )
                                    
                                    CounterView(
                                        progress: viewModel.rightProgress,
                                        total: "\(data.rechargeAndRegisterRule?.getAwardSingleRechargeAmount ?? 0)",
                                        finishedNumbers: viewModel.isActivityStarted ?  viewModel.registerActivityCustomerInfo?.maxSingleRecharge ?? 0.00 : 0, 
                                        text: mobileTodayDeposit.localizable
                                    )
                                    
                                }
                                HStack {
                                    CustomText(mobileTipsMeetAnyOfTheConditionsTo.localizable, textColor: .commonText, font: .interRegular(size: 12))
                                    Spacer()
                                }
                                .padding(.top, 6)
                                .padding(.bottom, 10)
//                                if UserDataManager.shared.isUserLoggedIn() == true {
                                    let size = ((UIScreen.screenWidth-(Dimens.largePadding*2) - (11*3))/4)
                                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 11), count: 4), spacing: 11) {
                                        
                                        ForEach(0..<viewModel.arrAwardProgram .count, id: \.self) { i in
                                            ZStack {
                                                Image(.dayBGImg)
                                                    .resizable()
                                                    .frame(width: size, height: 110)
                                                VStack(spacing: 0) {
                                                    CustomText(
                                                        "\(mobileDay.localizable) \(viewModel.arrAwardProgram [i].day ?? "0")",
                                                        textColor: .activityDayCardText,
                                                        font: .interRegular(size: 12),
                                                        align: .center
                                                    )
                                                    .frame(height: 22 )
                                                    ZStack(alignment: .center) {
                                                        Image(.dayBGCenterImg)
                                                            .resizable()
                                                            .frame(width: 29, height: 29, alignment: .center)
                                                            .padding(
                                                                .top,
                                                                ((viewModel.isActivityStarted || viewModel.isActivityCompleted) &&
                                                                 viewModel.arrAwardProgram[i].status == .inProgress) ||
                                                                viewModel.arrAwardProgram[i].status == .recieved ? 8 : 18
                                                            )
                                                        
                                                        Image(viewModel.showImgBaseOnStatus(awardProgram: viewModel.arrAwardProgram[i]))
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(width: 11, height: 11, alignment: .center)
                                                            .padding(.top, ((viewModel.isActivityStarted || viewModel.isActivityCompleted) &&
                                                                            viewModel.arrAwardProgram[i].status == .inProgress) ||
                                                                     viewModel.arrAwardProgram[i].status == .recieved ? 8 : 18)
                                                    }
                                                    
                                                    CustomText(
                                                        "\(UserPreference.shared.getUserCurrencty())\(viewModel.arrAwardProgram [i].amount ?? 0)",
                                                        textColor: .commonText,
                                                        font: .interBold(size: 13),
                                                        align: .center
                                                    )
                                                    .frame(height: 22 )
                                                    if viewModel.isActivityStarted || viewModel.isActivityCompleted {
                                                        if viewModel.arrAwardProgram[i].isToday ?? false && (
                                                            viewModel.arrAwardProgram[i].status == .inProgress || viewModel.arrAwardProgram[i].status == .recieved
                                                        ) {
                                                            CustomButton(
                                                                title: mobileRecieve.localizable,
                                                                font: .interRegular(size: 12),
                                                                width: 70,
                                                                height: 20,
                                                                isDisabled: !viewModel.isRecieveEnabled,
                                                                action: {
                                                                    viewModel.getRegisterRewardReceive(activityId: self.activityId)
                                                                }
                                                            )
                                                            .padding(.horizontal, 4)
                                                        }
                                                    }
                                                    Spacer()
                                                }.padding(.horizontal, 6)
                                            }
                                        }
                                    }
//                                } else {
//                                    VStack {
//                                        CustomText(mobileToViewTheWinningInformation.localizable, textColor: .commonText, font: .interMedium(size: 14))
//                                        CustomButton(title: mobileLogin.localizable, width: 80, height: 40) {
//                                                isShowRedEnvelopIc = false
//                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
//                                                    showLoginScreen = true
//                                                }
//                                        }
//                                    }
//                                    .padding(16)
//                                    .frame(width: UIScreen.screenWidth - 32)
//                                    .background(.boxBg)
//                                    .cornerRadius(10)
//                                    .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.textFieldBorder))
//                                    
//                                }
                                CustomText("\(mobileEventRules.localizable) :", textColor: .commonText, font: .interBold(size: 16))
                                    .padding(.bottom, 6)
                                var contentText: AttributedString {
                                    let combinedNSAttributedString = NSMutableAttributedString()
                                    
                                    for nsAttrString in viewModel.description {
                                        combinedNSAttributedString.append(nsAttrString)
                                    }
                                    
                                    let result = AttributedString(combinedNSAttributedString)
//                                    result.foregroundColor = .commonText
                                    return result
                                }
                                
                                Text(contentText)
                                    .multilineTextAlignment(.leading)
                                //                                .lineLimit(4)
                                //                                .lineSpacing(8)
                                    .padding(.bottom, 7)
                            }
                            .padding(.top, 16)
                            
                        } else if (viewModel.activityDetails == nil && viewModel.registerActivityCustomerInfo == nil) || viewModel.activityDetails == nil {
                            DataView(isEmpty: true, content: {})
                                .padding(.top, UIScreen.screenHeight/5)
                        }
                    }
                        .refreshable {
                          self.bonusApi()
                        }
                     
                    }
            }
            .padding(.horizontal, Dimens.largePadding)
        //    .padding(.top, 10)
        }
       // .titleNav(title: title)
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: title) {
            presentationMode.wrappedValue.dismiss()
        })
        .navigationBarBackButtonHidden(true)
        .onAppear {
            self.bonusApi()
        }
        .background(NavigationLink("", destination: LoginView(), isActive: $openLogin).hidden())
    }
    
    func bonusApi() {
        
        viewModel.isRegisterActivityLoading = true

        if UserDataManager.shared.isUserLoggedIn() == true {
            viewModel.getCustomerBaseInfo(activityId: self.activityId){ _ in
                    viewModel.getActivityDetails(activityId: activityId) {
                        viewModel.isRegisterActivityLoading = false
                    }
            }
        } else {
            viewModel.getActivityDetails(activityId: activityId) {
                viewModel.isRegisterActivityLoading = false
            }
        }
    }
    }
struct CounterView: View {
     var progress: CGFloat
     var total: String
    var finishedNumbers: Double
    var text: String
    var body: some View {
        HStack(spacing: 8) {
            CircularProgressBar(progress: progress, color: .green)
                .frame(height: 48)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 0) {
                    CustomText("\(Int(finishedNumbers))", textColor: .yellow, font: .interBold(size: 20), align: .leading)
                    CustomText("/\(total)", textColor: .commonText, font: .interBold(size: 20))
                }
                HStack {
                    CustomText(text, textColor: .commonText, font: .interBold(size: 13), lineLimit: 1, align: .leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.trailing, 1)
            .padding(.top, 5)
            .padding(.bottom, 2)
        }
        .padding(.leading, 8)
        .frame(maxWidth: .infinity)
        .frame(height: 70)
        .background(.textfieldBG)
        .cornerRadius(10)
        .overlay(RoundedRectangle(cornerRadius: 10).inset(by: 0.5).stroke(.main))
        
    }
}

struct CircularProgressBar: View {
     var progress: CGFloat
    @State private var animatedProgress: CGFloat = 0.0
    var color: Color
    @State private var displayedProgress: CGFloat = 0.0

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .background(
                    Circle()
                        .stroke(.gray, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                )
                .animation(.easeInOut(duration: 1.2), value: animatedProgress) // Apply animation directly here
            
            CustomText("\(Int(displayedProgress * 100))%", textColor: .commonText, font: .interBold(size: 14))
        }
        .onAppear {
            animatedProgress = progress
            animateDisplayedProgress(to: progress)
        }
    }
    
    private func animateDisplayedProgress(to progress: CGFloat) {
        let animationDuration: TimeInterval = 1.2
        let timerInterval: TimeInterval = 0.01
        let totalSteps = Int(animationDuration / timerInterval)
        let incrementStep = progress / CGFloat(totalSteps)
        
        Timer.scheduledTimer(withTimeInterval: timerInterval, repeats: true) { timer in
            if displayedProgress < progress {
                displayedProgress += incrementStep
            } else {
                displayedProgress = progress
                timer.invalidate()
            }
        }
    }
}

struct RegisterActivityShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading) {
                let size = ((UIScreen.screenWidth-(Dimens.largePadding*2) - (11*3))/4)
                ShimmerView()
                    .cornerRadius(Dimens.cornerRadius)
                    .frame(height: (UIScreen.screenWidth-32)/3)
                    .padding(.bottom, 10)
                
                ShimmerView()
                    .frame(width: 190, height: 19)  
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 19)
                
                ShimmerView()
                    .frame(width: 60, height: 19)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth/2 - 32, height: 18)
                    .padding(.top, 10)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 18)
                ShimmerView()
                    .frame(width: 110, height: 18)
                    .padding(.bottom, 16)
                
                HStack(spacing: 10) {
                    ShimmerView()
                    ShimmerView()
                }
                .frame(width: UIScreen.screenWidth - 32, height: 70)
                ShimmerView()
                    .frame(width: 190, height: 19)
                    .padding(.bottom, 16)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 11), count: 4), spacing: 11) {
                    ForEach(0..<30, id: \.self) { _ in
                        ShimmerView()
                            .frame(width: size, height: 110)
                    }
                }
            }
            .padding(.top, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
    
    }
    
}
