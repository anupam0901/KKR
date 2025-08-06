//
//  LuckyWheelView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 18/9/24.
//

import SwiftUI
import SwiftUIIntrospect
import Foundation
import Kingfisher
struct LuckyWheelView: View {
    let activityId: Int
    @StateObject var viewModel = ActivityViewModel()
    @StateObject var luckyWheelVM = LuckyWheelViewModel()
    @EnvironmentObject var alertManager: GlobalAlertManager
    @State private var showLoginScreen = false
    @State private var isSpin: Bool = false // For toggle the spin
    @State private var isSpinning: Bool = false // For know the spinning wheel is Spinning
    @State var congratsCardIndex: Int = 0
    @State private var selectedIndex: Int = 0 // For getting selected result of Spinning Wheel
    @State private var isShowSpinList: Bool = false
    @State private var isShowDatail: Bool = false
    @State private var isShowCongratCard: Bool = false
    @State private var deductionAlert: Bool = false
    @State private var alertMsg: String = ""
    @State private var totalAmount: String = ""
    @State var firstCoinSize: CGFloat = 0.7
    @State var secondCoinSize: CGFloat = 0.8
    @State var thirdCoinSize: CGFloat = 0.8
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("isShowRedEnvelopIc") var isShowRedEnvelopIc: Bool = false
    @AppStorage("isCheckedForPrompt") var isCheckedForPrompt: Bool = false
    @State private var userMoney = UserDataManager.shared.getUserMoney()
    @State var isAnimate: Bool = false
    @State private var firstCoindOffsetY: CGFloat = 0.0
    @State private var scondCoindOffsetY: CGFloat = 0.0
    @State private var thirdCoindOffsetY: CGFloat = 0.0
    @State var popupType: PopUpType = .winCard
    @Namespace var animation
    @State private var animateSlide = false
    @State private var scaleAnimate = false
    @State private var showWinCard = false
    @State private var insertIndex = 0 // Default index to insert the new card
    @State private var openAddBankCardView: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
//            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 0) {
                        titleView
                        Spacer()
                        if let spin = viewModel.activityDetails?.hotWheelRule {
                            VStack(spacing: 0) {
                                ZStack(alignment: .top) {
                                    topLeftAnimatedCoin
                                    leftRightHandlesView
                                    VStack(spacing: 30) {
                                        ZStack(alignment: .top) {
                                            Image(.wheelBgRect)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: UIScreen.screenWidth*0.73, height: UIScreen.main.bounds.width*0.73)
                                            
                                            Text(mobileGoodLuck.localizable)
                                                .foregroundStyle(Color.goodLuckText)
                                                .font(.robotoBold(size: 20))
                                                .shadow(color: Color(hex: "FF2B43"), radius: 2, x: 0, y: 2)
                                                .padding(.top, 50)
                                        }
                                        ZStack {
                                            Image(.wheelFooter)
                                                .resizable()
//                                                .scaledToFit()
                                                .frame(width: UIScreen.screenWidth*0.94)
                                            footerAnimatedCoins
                                        }.frame(width: UIScreen.screenWidth*0.94)
                                    }
                                    Group {
                                        supportHandleView
                                        WheelView(
                                            spin.awardCos ?? [],
                                            id: \.image,
                                            selectedIndex: selectedIndex,
                                            label: { i in
                                                CustomText(luckyWheelVM.amountTypeFormat(type: spin.awardCos?[i].awardType ?? 0, amount: spin.awardCos?[i].amount ?? 0),
                                                           textColor: .sliceAmount, font: .interBold(size: 20))
                                            },
                                            image: { i in
                                                KFImage(URL(string: spin.awardCos?[i].image ?? ""))
                                                    .resizable()
                                                    .scaledToFit()
                                                    .frame(width: 22, height: 22)
                                            },
                                            isClick: $isSpin,
                                            action: { item in
                                                print(item)
                                                isSpinning = false
                                                withAnimation {
                                                    popupType = .winCard
//                                                    isShowCongratCard = true
                                                    addNewCard()
                                                }
                                            }
                                        )
                                        .frame(width: UIScreen.main.bounds.width*0.74, height: UIScreen.main.bounds.width*0.74)
                                        .overlay(content: {
                                            if isSpinning {
                                                Circle().fill(.clear)
                                                    .overlay( ShiningShimmer())
                                                    .mask(Circle())
                                            }
                                        })
                                    }.padding(.top, 95)
                                }.frame(height: UIScreen.main.bounds.width*0.74).padding(.top, 54)
                                
                                HStack {
                                    if let money = Float(userMoney?.money ?? "0.0"), let cost = spin.costAmount {
                                        let alertMsg = mobileWillBeDeductFromYourWallet.localizable.replacingOccurrences(of: "%", with: Utilize.formatToCurrency(cost))
                                        
                                        SpinButtonView(text: "\(Utilize.formatToCurrency(cost, withFractionZero: false))/\(mobileSpin.localizable)",
                                                       isLeft: true,
                                                       isDisbled: isSpinning || !viewModel.isActivityStarted || viewModel.isActivityCompleted || !UserDataManager.shared.isUserLoggedIn(),
                                                       onTap: {
                                            
                                            if !isSpinning {
                                                SoundManager.instance.playSound(named: "spinBtnSound", ext: "wav")
                                                if money < Float(cost) {
                                                    Toast.showNegativeMessage(message: mobileInsufficientBalance.localizable)
                                                } else {
                                                if isCheckedForPrompt {
                                                    paidSpinApi()
                                                } else {
                                                    alertManager.showAlert(type: .prompMessage, title: mobileAlert.localizable, subTitle: alertMsg,
                                                                           onConfirm: {
                                                        paidSpinApi()
                                                    }, onCancel: {isCheckedForPrompt = false})
                                                }
                                            }
                                            }
                                        },
                                                       onTapWhenNotLogin: {
                                            isShowRedEnvelopIc = false
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                                showLoginScreen = true
                                            }
                                        })
                                    }
                                    
                                    // MARK: Spin Button Free
                                    let spinText = (luckyWheelVM.turntableNum?.lotteryCnt ?? 0) > 1 ? mobileFreeSpins.localizable : mobileFreeSpin.localizable
                                    SpinButtonView(text: spinText.replace(target: "@", withString: "\(luckyWheelVM.turntableNum?.lotteryCnt ?? 0)"),
                                                   isLeft: false,
                                                   isDisbled: (luckyWheelVM.turntableNum?.lotteryCnt ?? 0) < 1 || isSpinning  || !viewModel.isActivityStarted ||
                                                   viewModel.isActivityCompleted || !UserDataManager.shared.isUserLoggedIn(),
                                                   onTap: {
//                                        SoundManager.instance.playSound(named: "spinBtnSound")
                                        freeSpinApi(rule: spin)
                                    }, onTapWhenNotLogin: {
                                        isShowRedEnvelopIc = false
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                            showLoginScreen = true
                                        }
                                    })
                                }.frame(height: 50).padding(.top, 70)
                                ZStack(alignment: .center) {
                                    Image(.claimListBg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: UIScreen.screenWidth - 20, height: 120)
                                    
                                    if UserDataManager.shared.isUserLoggedIn() == true {
                                        Group {
                                            if let turntableAward = luckyWheelVM.turntableAward, !turntableAward.isEmpty {
                                                ScrollView(.horizontal, showsIndicators: false) {
                                                    HStack(spacing: 0) {
                                                        ForEach(Array(turntableAward.enumerated()), id: \.element) { i, item in
                                                            CongratulationCard(amount: luckyWheelVM.amountTypeFormat(type: item.awardType ?? 0,
                                                                                                                     amount: item.awardAmount ?? 0),
                                                                               isDisable: isSpinning) {
                                                                congratsCardIndex = i
                                                                totalAmount = luckyWheelVM.amountTypeFormat(type: item.awardType ?? 0,
                                                                                                            amount: item.awardAmount ?? 0)
                                                                popupType = .claim
                                                                isShowCongratCard = true
                                                            }
                                                                                                                     .opacity(item.isAdded ? 1 : 0)
//                                                            .animation(.easeInOut(duration: 0.8), value: luckyWheelVM.turntableAward)
                                                        }
                                                    }
                                                }.frame(width: UIScreen.screenWidth - 30, height: 120)
                                            } else {
                                                CustomText(mobileNoPrizeToClaim.localizable, textColor: .white, font: .robotoBold(size: 24))
                                            }
                                        }
                                    } else {
                                        VStack(spacing: 4) {
                                            CustomText(mobileToViewTheWinningInformation.localizable, textColor: .white, font: .interSemiBold(size: 14), lineLimit: 1)
                                            CustomButton(title: mobileLogin.localizable, font: .interBold(size: 16), textColor: .white, width: 60, height: 35) {
                                                showLoginScreen = true
                                            }
                                        }
                                        Spacer()
                                    }
                                }
                                Spacer()
                                ZStack {
                                    Image(luckyWheelVM.turntableAward?.count == 0 || isSpinning ? .disableClaimAll :.claimAllBtnBg)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: UIScreen.screenWidth*0.6, height: 38)
                                    CustomText(mobileClaimAll.localizable, textColor: luckyWheelVM.turntableAward?.count == 0 ||
                                               isSpinning ? .white : .sliceAmount, font: .robotoBold(size: 14))
                                    
                                } .frame(width: UIScreen.screenWidth*0.6, height: 38).padding(.top, 5).onTapGesture {
                                    if luckyWheelVM.turntableAward?.count ?? 0 > 0 && !isSpinning {
                                      
                                        if let turntableAward = luckyWheelVM.turntableAward, !turntableAward.isEmpty {
                                            let amounts = turntableAward.compactMap { $0.awardAmount }.reduce(0, +)
                                            totalAmount = Utilize.formatToCurrency(amounts, withFractionZero: false)
                                        }
                                        popupType = .claimAll
                                        isShowCongratCard = true
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, UIScreen.screenWidth <= 375 ? 25 : 0)
                }
                .introspect(.scrollView, on: .iOS(.v13, .v14, .v15, .v16, .v17, .v18)) { scrollView in
                    scrollView.bounces = false
                }
            // MARK: Toolbar
            HStack(spacing: 10) {
                Button {
                    self.presentationMode.wrappedValue.dismiss()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8).fill(Color(hex: "171A2A").opacity(0.5)).frame(width: 30, height: 30)
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.white)
                            .frame(width: 20, height: 40)
                    }
                }
                Spacer()
                if UserDataManager.shared.isUserLoggedIn() == true {
                    VStack(spacing: 3) {
                        
                        HStack {
                            
                            Image(.wheelWalletIc)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                                .padding(.leading, viewModel.isMoneyLoading ? 5 : 0)
                            if viewModel.isMoneyLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color.white))
                                    .frame(width: 13, height: 13)
                                    .padding(.horizontal, 15)
                            } else {
                                HStack(spacing: 0) {
                                    Text(UserPreference.shared.getUserCurrencty())
                                        .foregroundStyle(Color.goldSpinWalletBalance)
                                        .font(.interSemiBold(size: 14))
                                    Text( String(format: "%.2f", Configuration.userBalance))
                                        .foregroundStyle(Color.goldSpinWalletBalance)
                                        .font(.interSemiBold(size: 14))
                                    
                                }
                                Button {
                                    viewModel.getUserMoneyData { _ in
                                    }
                                } label: {
                                    Image(.wheelWalletRefresh)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 15, height: 15)
                                }
                            }
                            }
                    }
                    .frame(height: 40)
                    .padding(.horizontal, 6)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(25)
                }
                if viewModel.isActivityStarted || viewModel.isActivityCompleted {
                    Button {
                        isShowSpinList = true
                    } label: {
                        Image(.newWheelListIc)
                            .resizable()
                            .frame(width: 40, height: 40)
                    }
                }
                Button {
                    isShowDatail = true
                } label: {
                    Image(.wheelInfoIc)
                        .resizable()
                        .frame(width: 40, height: 40)
                }
            }
            .padding(.horizontal, Dimens.largePadding)
            .frame(height: 45)
            let value = luckyWheelVM.amountTypeFormat(type: luckyWheelVM.successSpin?.awardType ?? 0,
                                                      amount: luckyWheelVM.successSpin?.awardAmount ?? 0)
            if let newCard = luckyWheelVM.newSuccessSpin {
                CongratulationOverlay(
                    isShowCongratCard: $showWinCard,
                    popupType: $popupType,
                    amount: popupType == .winCard ? value : totalAmount,
                    onClaim: {},
                    onClose: {}
                )
                .position(centerPosition())
                .offset(animateSlide ? calculateSlideOffset(for: 0) : .zero)
                .scaleEffect(animateSlide ? 0.5 : 1.0, anchor: .leading) // Smooth scaling
                .animation(.easeInOut(duration: 1.0), value: animateSlide)
                .zIndex(animateSlide ? 1 : 0) // Ensure it stays above the list
            }
        }//
        .background(
            Image(.newBg)
                .resizable()
                .scaledToFill().frame(maxWidth: .infinity, maxHeight: .infinity).edgesIgnoringSafeArea(.all).offset(y: 28))
        .blur(radius: isShowSpinList || isShowDatail || isShowCongratCard ? 3.0 : 0.01, opaque: false)
       
        .navigationBarHidden(true)
        .overlay {
            SpinListView(isShowSpinList: $isShowSpinList, activityId: activityId)
                .environmentObject(luckyWheelVM)
        }
        .overlay {
            LuckyWheelDetailView(isShowDatail: $isShowDatail, detail: viewModel.activityDetails)
        }
        .overlay {
            let value = luckyWheelVM.amountTypeFormat(type: luckyWheelVM.successSpin?.awardType ?? 0,
                                                      amount: luckyWheelVM.successSpin?.awardAmount ?? 0)
            GeometryReader { geometry in
                CongratulationOverlay(isShowCongratCard: $isShowCongratCard, popupType: $popupType, amount: popupType == .winCard ? value : totalAmount, onClaim: {
                    if popupType == .claim {
                        isShowCongratCard = false
                        if let turntableAward = luckyWheelVM.turntableAward, !turntableAward.isEmpty {
                            luckyWheelVM.onReceiveTurnTable(activityId: activityId,
                                                            recordId: turntableAward[congratsCardIndex].recordID ?? 0) { success in
                                if success {
                                    luckyWheelVM.turntableAward?.remove(at: congratsCardIndex)
                                    withAnimation {
                                        viewModel.getUserMoneyData { _ in
                                            userMoney = UserDataManager.shared.getUserMoney()
                                        }
                                    }
                                }
                            }
                        }
                    } else if popupType == .claimAll {
                        claimAll()
                    }
                }, onClose: {
                    isShowCongratCard = false
                    
                }).position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onAppear {
            onAppearApiCall()
        }
        .onDisappear {
            SoundManager.instance.stopSound()
        }
//        .onChange(of: isShowCongratCard) { _ in
//            if !isShowCongratCard && popupType == .winCard {
//                if let value = luckyWheelVM.successSpin {
//                    withAnimation(.spring()) {
//                        luckyWheelVM.turntableAward?.append(value)
//                    }
//                }
//            }
//        }
        .background(NavigationLink("", destination: LoginView(), isActive: $showLoginScreen).hidden())
        .background(
            NavigationLink("", destination: AddBankCardView(), isActive: $openAddBankCardView).hidden()
        )
    }
}

extension LuckyWheelView {
    func addNewCard() {
        showWinCard = true
        guard luckyWheelVM.newSuccessSpin == nil else { return } // Avoid overlapping animations

        let slideStartDelay: TimeInterval = 0.3
        let slideDuration: TimeInterval = 1.0
        let placeholderReplaceDelay: TimeInterval = slideStartDelay + slideDuration

        // Create the new card
        luckyWheelVM.newSuccessSpin = luckyWheelVM.successSpin

        // Add placeholder to create space
        DispatchQueue.main.asyncAfter(deadline: .now() + slideStartDelay) {
            withAnimation(.easeInOut(duration: slideDuration)) {
                luckyWheelVM.turntableAward?.insert(
                    AnonymousAwardModel(
                        recordID: 0,
                        memberName: "",
                        memberAccount: "",
                        awardType: 0,
                        awardAmount: 0.0,
                        date: "",
                        multiplier: 0.0,
                        isAdded: false
                    ),
                    at: 0
                )
            }
        }

        // Start the slide animation
        DispatchQueue.main.asyncAfter(deadline: .now() + slideStartDelay) {
            animateSlide = true
            scaleAnimate = true
        }

        // Replace placeholder with the actual card after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + placeholderReplaceDelay) {
            if let newCard = luckyWheelVM.newSuccessSpin {
                withAnimation(.easeInOut(duration: 0.5)) {
                    luckyWheelVM.turntableAward?[0] = newCard
                    luckyWheelVM.turntableAward?[0].isAdded = true
                    scaleAnimate = false
                    animateSlide = false
                    luckyWheelVM.newSuccessSpin = nil
                }
                showWinCard = false
            }
        }
    }
    
    func centerPosition() -> CGPoint {
        CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2 - 100)
    }

    func calculateSlideOffset(for index: Int) -> CGSize {
        // Assuming each card's width and spacing
        let cardWidth: CGFloat = 150
        let cardSpacing: CGFloat = 10

        // Horizontal offset to align with index in list
        let xOffset = -(UIScreen.main.bounds.width / 2.7) + (cardWidth / 2) + CGFloat(index) * (cardWidth + cardSpacing)

        // Vertical offset to match the bottom list's Y position
        let yOffset = UIScreen.main.bounds.height / 1.6// Adjust based on layout

        return CGSize(width: xOffset, height: yOffset)
    }

    var topCoinAnimation: Animation {
        Animation
            .easeInOut(duration: 0.7)
            .repeatForever()
    }
    var leftCoinAnimation: Animation {
        Animation
            .easeInOut(duration: 0.4)
            .repeatForever()
    }
    var rightCoinAnimation: Animation {
        Animation
            .easeInOut(duration: 0.6)
            .repeatForever()
    }
    
    var footerAnimatedCoins: some View {
        HStack {
            VStack {
                Image(.animatedCoin2)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 26)
                    .scaleEffect(secondCoinSize)
                    .offset(y: scondCoindOffsetY)
                    .onAppear {
                        withAnimation(self.leftCoinAnimation) {
                            self.secondCoinSize = 1
                            self.scondCoindOffsetY = -13.0
                        }
                    }
            }.padding(.leading, UIScreen.screenWidth <= 375 ? 3 : 8 )
                .padding(.bottom, 93)
            Spacer()
            VStack {
                Image(.animatedCoin3)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 47, height: 49)
                    .scaleEffect(thirdCoinSize)
                    .onAppear {
                        withAnimation(self.rightCoinAnimation) {
                            self.thirdCoinSize = 1
                        }
                    }
            }.padding(.trailing, 35)
                .padding(.top, 50)
        } .frame(width: UIScreen.screenWidth*0.90)
        
    }
    var titleView: some View {
        ZStack {
            Image(.headerBg)
                .resizable()
                .scaledToFit()
                .frame(width: UIScreen.screenWidth * 0.9, height: UIScreen.screenWidth * 0.4)
            Image(.luckyWheelTitle)
                .resizable()
                .scaledToFit()
                .frame(width: UIScreen.screenWidth * 0.64, height: UIScreen.screenWidth * 0.17)
                .padding(.bottom, 9)
        } .frame(height: UIScreen.screenWidth * 0.17).padding(.top, UIScreen.screenWidth == 393 ? 50 : 57)
        
    }
    var leftRightHandlesView: some View {
        HStack {
            Image(.leftBg)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 70)
            Spacer()
            Image(.rightBg)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 70)
        }  .frame(width: UIScreen.screenWidth*0.84, height: 70).padding(.top, 70)
    }
    var supportHandleView: some View {
        VStack {
            HStack {
                Image(.wheelHandle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 50)
                Spacer()
                Image(.wheelHandle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 50)
                    .rotationEffect(.degrees(-90))
                
            }.frame(width: UIScreen.main.bounds.width * 0.76).offset(y: 23)
            Spacer()
            HStack {
                Image(.wheelHandle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 50)
                    .rotationEffect(.degrees(-90))
                Spacer()
                Image(.wheelHandle)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 50)
                
            }.frame(width: UIScreen.main.bounds.width * 0.73).offset(y: 23)
        }.frame(height: UIScreen.main.bounds.width * 0.64)
        
    }
    var topLeftAnimatedCoin: some View {
        HStack {
            Image(.animatedCoin1)
                .resizable()
                .scaledToFit()
                .frame(width: 65, height: 55)
                .scaleEffect(firstCoinSize)
                .offset(y: firstCoindOffsetY)
                .onAppear {
                    withAnimation(self.topCoinAnimation) {
                        self.firstCoinSize = 1
                        self.firstCoindOffsetY = 9.0
                    }
                }
            Spacer()
        }.frame(width: UIScreen.screenWidth*0.90).padding(.top, 30)

    }
    func onAppearApiCall() {
        CustomLoader.show(autoHide: true)
        let group = DispatchGroup()
        group.enter()
        viewModel.getActivityDetails(activityId: self.activityId) {
            
            group.leave()
        }
        if UserDataManager.shared.isUserLoggedIn() == true {
            group.enter()
            
            viewModel.getUserMoneyData { _ in
                userMoney = UserDataManager.shared.getUserMoney()
                group.leave()
            }
            
            group.enter()
            luckyWheelVM.getTurntableAward(activityId: self.activityId) {_ in
                group.leave()
            }
            
            group.enter()
            luckyWheelVM.getTurntableNum(activityId: self.activityId) {
                group.leave()
            }
            
        }
        group.notify(queue: .main) {
            CustomLoader.hide()
        }
    }
    func freeSpinApi(rule: HotWheelRule) {
        if rule.bindCard == true && luckyWheelVM.turntableNum?.bindCard == false {
            alertManager.showAlert(type: .none,
                                   title: mobileAlert.localizable,
                                   subTitle: mobileYouHaveNotBindBankCardYet.localizable,
                                   haveCrossBtn: true,
                                   confirmButtonTitle: mobileProceed.localizable,
                                   cancelButtonTitle: "",
                                   onConfirm: {
                openAddBankCardView = true
            })
            return
        } else if let cnt = luckyWheelVM.turntableNum?.rechargeCnt, cnt < (rule.rechargeTimes ?? 0) {
            alertManager.showAlert(type: .none,
                                   title: mobileAlert.localizable,
                                   subTitle: mobileYouNeedMoreRechargesBeforeSpin.localizable.replace(target: "@", withString: "\(rule.rechargeTimes ?? 0)"),
                                   haveCrossBtn: true,
                                   confirmButtonTitle: mobileProceed.localizable,
                                   cancelButtonTitle: "",
                                   onConfirm: {
                self.presentationMode.wrappedValue.dismiss()
                Configuration.openDepostiView = true
            })
            return
        }
        if !isSpinning {
            SoundManager.instance.playSound(named: "spinBtnSound", ext: "wav")
            isSpinning = true // flag for disable the button while spinning wheel is spinning
            luckyWheelVM.onTapTurntableLottery(activityId: activityId, lotteryType: 1) { data in
                if let data {
                    if let index = viewModel.activityDetails?.hotWheelRule?.awardCos?.firstIndex(where: {$0.amount == data.award && $0.awardType == data.type}) {
                        luckyWheelVM.turntableNum?.lotteryCnt! -= 1
                        selectedIndex = index // asign the index to spining wheel to stop on selectedIndex
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                            self.isSpin.toggle() // for make tver spinning wheel work
                        }
                    }
                } else {
                    isSpinning = false
                }
            }
        }
    }
    func paidSpinApi() {
//        SoundManager.instance.playSound(named: "spinBtnSound")
        isSpinning = true
        luckyWheelVM.onTapTurntableLottery(activityId: activityId, lotteryType: 2) { data in
            if let data {
                if let index = viewModel.activityDetails?.hotWheelRule?.awardCos?.firstIndex(where: {$0.amount == data.award && $0.awardType == data.type}) {
                    selectedIndex = index // asign the index to spining wheel to stop on selectedIndex
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                        self.isSpin.toggle() // for make tver spinning wheel work
                    }
                    withAnimation {
                        viewModel.getUserMoneyData { _ in
                            self.userMoney = UserDataManager.shared.getUserMoney()
                        }
                    }
                }
            } else {
                isSpinning = false
            }
        }
    }
    
    func claimAll() {
        isShowCongratCard = false
        CustomLoader.show(autoHide: true)
        viewModel.claimActivityAmount(activityId: self.activityId) { success in
            if success {
                
                luckyWheelVM.getTurntableAward(activityId: self.activityId) { success in
                    if success {
                        CustomLoader.hide()
                        withAnimation {
                            viewModel.getUserMoneyData { _ in
                                userMoney = UserDataManager.shared.getUserMoney()
                                Toast.showPositiveMessage(message: mobileClaimedSuccessfully.localizable)
                            }
                        }
                    } else {
                        CustomLoader.hide()
                    }
                }
            } else {
                CustomLoader.hide()
            }
        }
    }
}

struct ShiningShimmer: View {
    @State var animate: Bool = false
    
    var body: some View {
        LinearGradient(
            gradient: Gradient(
                colors: [
                    .clear, .clear, .clear, .clear,
                    .clear, .clear, .clear, .clear,
                    .white.opacity(0.54),
                    .white.opacity(0.3),
                    .clear, .clear, .clear, .clear,
                    .clear, .clear, .clear, .clear
                ]
            ),
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: 700, height: 700)
        .rotationEffect(.degrees(20))
        .offset(x: animate ? 350 : -350)
        .mask(
            Circle()
                .frame(width: 350, height: 350)
        )
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                animate = true
            }
        }
    }
}
