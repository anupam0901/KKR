//
//  AgentIntroductionView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/09/23.
//

import SwiftUI
struct AgentCommissionText {
    let title: String
    let subTitle: String
}
struct AgentIntroductionView: View {
    @EnvironmentObject var viewModel: AgentCenterViewModel
    @Environment(\.presentationMode) var presentationMode
    var arrB: [String] = ["B1", "B2", "B3"]

    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            if viewModel.introductionApiLoading {
                AgentIntroductionShimmer()
            } else {
                ScrollView(showsIndicators: false) {
                    VStack {
                        if let _ = viewModel.introductionData {
                            CustomText(mobileThreeLevelAgentMode.localizable, textColor: .commonText, font: .interRegular(size: 16)).padding(.horizontal, 20)
                            AgentIntroductionItemView(heading: "A", arrString:
                                                        [
                                                            .init(title: mobileDirectCommission.localizable,
                                                                  subTitle: getALevelText().0),
                                                            .init(title: mobileAffiliationCommission.localizable,
                                                                  subTitle: getALevelText().1)
                                                        ])
                            .frame(width: UIScreen.screenWidth - 20)
                            AgentIntroductionCardViewB(firstCommission: Float(viewModel.firstCommission) ?? 0.0, secondCommission: Float(viewModel.secondCommission) ?? 0.0)
                            AgentIntroductionCardViewC(firstCommission: Float(viewModel.firstCommission) ?? 0.0)
                            AgentIntroductionCardViewD()
                            AgentMapLineView(isCenterOnly: true)
                            AgentIntroductionItemView(heading: "E", arrString: [
                                .init(title: mobileUnableToCntribute.localizable, subTitle: "")])
                            .frame(width: UIScreen.screenWidth * 0.3)
                            AgentCommissionBreakdownView(firstCommission: Float(viewModel.firstCommission) ?? 0.0,
                                                         secondCommission: Float(viewModel.secondCommission) ?? 0.0,
                                                         thirdCommission: Float(viewModel.thirdCommission) ?? 0.0)
                        }
                            if viewModel.introductionData == nil {
                                DataView(isEmpty: true, content: {})
                                    .padding(.top, UIScreen.screenHeight/5)
                            }
                        }
                            .padding(.top, 16)
                            .padding(.bottom, 16)
                    }
                
                Spacer()
            }
        }
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: mobileIntroduction.localizable) {
            presentationMode.wrappedValue.dismiss()
        })
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.getPeopleProportionData()
           
        }
    }
    private func getALevelText() -> (title: String, subTitle: String) {
        let firstCommission = Float(viewModel.firstCommission)
        let secondCommission = Float(viewModel.secondCommission)
        let thirdCommission = Float(viewModel.thirdCommission)
        
        let titleValue = ((firstCommission ?? 0.0) * 30000 / 100)
        let amount = ((thirdCommission ?? 0.0) * 30000 / 100) + ((secondCommission ?? 0.0) * 38000 / 100)
        
        let title = String(format: "30000*\(firstCommission ?? 0.0)%% = %.2f", titleValue)
             let subTitle = String(format: "38000*\( secondCommission ?? 0.0)%%+30000*\(thirdCommission ?? 0.0)%% = %.2f", amount)
        
        return (title, subTitle)
    }
}

// MARK: - B Commission
struct AgentIntroductionCardViewB: View {
    var firstCommission: Float
    var secondCommission: Float
    var body: some View {
        AgentMapLineView(isCenterLine: true)
        HStack {
            let titleValue = firstCommission*38000/100
            let title = String(format: "38000*\(firstCommission)%%\n= %.2f", titleValue)
            let amount = ((secondCommission) * 45000 / 100)
            let subTitle = String(format: "45000*\(secondCommission)%%\n= %.2f", amount)
            AgentIntroductionItemView(heading: "B1", arrString: [
                .init(title: mobileDirectCommission.localizable,
                      subTitle: title),
                .init(title: mobileAffiliationCommission.localizable,
                      subTitle: subTitle)
            ])
            AgentIntroductionItemView(heading: "B2", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "10000")])
            AgentIntroductionItemView(heading: "B3", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "20000")])
        }
        .frame(width: UIScreen.screenWidth-20)
    }
}
struct AgentIntroductionCardViewC: View {
    var firstCommission: Float
    var body: some View {
        AgentMapLineView(isLeftLine: true)
        HStack {
            let firstVal = firstCommission * 45000/100
            let firstTitle = String(format: "45000*\(firstCommission)%%\n= %.2f", firstVal)
            AgentIntroductionItemView(heading: "C1", arrString:
                                        [.init(title: mobileDirectCommission.localizable,
                                               subTitle: firstTitle),
                                         .init(title: mobileMyRolling.localizable, subTitle: "15000")])
            AgentIntroductionItemView(heading: "C2", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "15000")])
            AgentIntroductionItemView(heading: "C3", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "8000")])
        }
        .frame(width: UIScreen.screenWidth-20)
    }
}
struct AgentIntroductionCardViewD: View {
    var body: some View {
        AgentMapLineView(isLeftLine: true)
        HStack {
            AgentIntroductionItemView(heading: "D1", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "10000")])
            AgentIntroductionItemView(heading: "D2", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "15000")])
            AgentIntroductionItemView(heading: "D3", arrString: [.init(title: mobileMyRolling.localizable, subTitle: "20000")])
        }
        .frame(width: UIScreen.screenWidth-20)
    }
}

struct AgentIntroductionItemView: View {
    let heading: String
    let arrString: [AgentCommissionText]
    var body: some View {
        VStack {
            VStack {
                CustomText(heading, textColor: .white, font: .interBold(size: 14))
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .frame(height: 42)
                    .background(.main)
                    .cornerRadius(16, corners: [.topLeft, .topRight])
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(0..<arrString.count, id: \.self) { i in
                        AgentIntroItemText(titleText: arrString[i].title, subTitleText: arrString[i].subTitle)
                    }
                    Spacer(minLength: 1)
                }
            }
            .background(.agentCardBG)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.textFieldBorder, lineWidth: 1)
            )
        }
        .padding(.top, 10)
//        ZStack {
//            Image(bgImage)
//                .resizable()
//       
//            .padding(.top, 40)
//        }
//        .padding(.top, 10)
    }
}

struct AgentIntroItemText: View {
    let titleText: String
    let subTitleText: String
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Rectangle()
                    .fill(Color.main)
                    .frame(width: 6, height: 6)
                    .cornerRadius(3)
                Text(titleText)
                    .multilineTextAlignment(.leading)
                    .font(.system(size: 12))
                Spacer()
            }
            .padding(.horizontal, 10)
            Text(subTitleText)
                .font(.system(size: 12))
                .padding(.leading, 24)
                .padding(.bottom, 4)
        }
        .padding(.bottom, 5)
    }
}

struct AgentMapLineView: View {
    var isCenterLine: Bool = false
    var isLeftLine: Bool = false
    var isCenterOnly: Bool = false
    
    var lineHeight: Double = 15
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                
                if isCenterOnly {
                    let b1StartPoint = CGPoint(x: 50, y: 0)
                    let b1EndPoint = CGPoint(x: 50, y: lineHeight)
                    path.move(to: b1StartPoint)
                    path.addLine(to: b1EndPoint)
                    
                    let startPoint1 = CGPoint(x: 50, y: lineHeight)
                    let endPoint1 = CGPoint(x: geometry.size.width/2, y: lineHeight)
                    path.move(to: startPoint1)
                    path.addLine(to: endPoint1)
                   
                    let b3StartPoint = CGPoint(x: geometry.size.width/2, y: lineHeight)
                    let b3EndPoint = CGPoint(x: geometry.size.width/2, y: lineHeight*2)
                    path.move(to: b3StartPoint)
                    path.addLine(to: b3EndPoint)
                    
                } else {
                    // Vertical Center B1-C1
                    let startPoint1 = CGPoint(x: 75, y: lineHeight)
                    let endPoint1 = CGPoint(x: geometry.size.width - 75, y: lineHeight)
                    path.move(to: startPoint1)
                    path.addLine(to: endPoint1)
                    
                    // C1
                    let b1StartPoint = CGPoint(x: 75, y: isLeftLine ? 0 : lineHeight)
                    let b1EndPoint = CGPoint(x: 75, y: lineHeight*2)
                    path.move(to: b1StartPoint)
                    path.addLine(to: b1EndPoint)
                    
                    // C2
                    let centerX = geometry.size.width / 2
                    let startPointC = CGPoint(x: centerX, y: isCenterLine ? 0 : lineHeight)
                    let endPointC = CGPoint(x: centerX, y: lineHeight*2)
                    path.move(to: startPointC)
                    path.addLine(to: endPointC)
                    
                    // C3
                    let b3StartPoint = CGPoint(x: UIScreen.screenWidth - 75, y: lineHeight)
                    let b3EndPoint = CGPoint(x: UIScreen.screenWidth - 75, y: lineHeight*2)
                    path.move(to: b3StartPoint)
                    path.addLine(to: b3EndPoint)
                }
            }
            .stroke(Color.gray, lineWidth: 1)
        }
    }
}

struct AgentCommissionBreakdownView: View {
    var firstCommission: Float
    var secondCommission: Float
    var thirdCommission: Float
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            let firstSentence = mobileAgentIntroductionFullSentence.localizable.replacingOccurrences(of: "%", with: "\(firstCommission)%").replacingOccurrences(
                of: "@",
                with: "\(secondCommission)%"
            ).replacingOccurrences(of: "$", with: "\(thirdCommission)%")
            CustomText(mobileAgentCommmissionBreakDown.localizable, textColor: .commonText, font: .interBold(size: 16))
                .padding(.bottom, 5)
            
            CustomText("1.\(firstSentence)", textColor: .commonText, font: .interRegular(size: 16))
            CustomText("2.\(mobileAgentIntroduction4.localizable)", textColor: .commonText, font: .interRegular(size: 16))
            CustomText("3.\(mobileAgentIntroduction5.localizable)", textColor: .commonText, font: .interRegular(size: 16))
//            Text(mobileAgentIntroductionTotalSentence.localizable)
//                .font(.custom("PingFangSC-Semibold", size: 15))
//                .foregroundColor(Color.commonText)
//                .padding(.top, 20)
//                .padding(.bottom, 1)
//            Text(String(format: "agency_desc".localizable, "\(firstCommission)%", "\(secondCommission)%", "\(thirdCommission)%"))
//                .font(.custom("PingFangSC", size: 12))
//                .foregroundColor(Color.commonText)
        }
        .padding(.top, 20)
        .padding(.horizontal, 12)
    }
}

struct AgentIntroductionShimmer: View {
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 16) {
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 20, height: 40)
                HStack(spacing: 10) {
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 20, height: 120)
                    ShimmerView()
                        .cornerRadius(16)
                    //                    .frame(width: UIScreen.screenWidth - 32, height: 156)
                    
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 32, height: 156)
                }
                .frame(width: UIScreen.screenWidth-20, height: 200)
                
                HStack(spacing: 10) {
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 20, height: 120)
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 32, height: 156)
                    
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 32, height: 156)
                }
                .frame(width: UIScreen.screenWidth-20, height: 170)
                
                HStack(spacing: 10) {
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 20, height: 120)
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 32, height: 156)
                    
                    ShimmerView()
                        .cornerRadius(16)
                    //                        .frame(width: UIScreen.screenWidth - 32, height: 156)
                }
                .frame(width: UIScreen.screenWidth-20, height: 140)
                
                HStack {
                    Spacer()
                    ShimmerView()
                        .frame(width: UIScreen.screenWidth * 0.3, height: 140)
                        .cornerRadius(16)
                    Spacer()
                    
                }
                HStack {
                    ShimmerView()
                        .padding(.leading, 10)
                        .frame(width: 250, height: 14)
                    Spacer()
                }
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth-20, height: 90)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth-20, height: 64)
                ShimmerView()
                    .frame(width: UIScreen.screenWidth-20, height: 64)
                //            .background(.inviteCodeCardBG)
                
                //            .overlay(
                //                RoundedRectangle(cornerRadius: 16)
                //                    .stroke(Color.textFieldBorder, lineWidth: 1)
                //            )
            }
            .padding(.top, 16)
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
            .clipped()
        }
    }
}
