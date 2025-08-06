//
//  AgentReportView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 20/09/23.
//

import SwiftUI

struct AgentReportView: View {
    @EnvironmentObject var viewModel: AgentCenterViewModel
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            ScrollView(showsIndicators: false) {
                if viewModel.reportApiLoading {
                    AgentReportShimmer()
                } else {
                    VStack {
                        // MARK: Removed this condition as per production requirement
//                        if let report = viewModel.reportData {
                            AgentReportDetailsCard(
                                titleText: mobileOverview.localizable,
                                totalComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.totalCommission ?? "0") ?? 0.00))",
                                commission: "\(viewModel.reportData?.allGroupNum ?? 0)",
                                turnover: "\(viewModel.reportData?.allChargeNum ?? 0)",
                                noOfMember: "\(viewModel.reportData?.allNumberOfBuyers ?? 0)",
                                betCount: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allRechargeAmount ?? "0") ?? 0.00))",
                                deposite: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allProfitAmount ?? "0") ?? 0.00))",
                                totalTurnover: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allBetAmount ?? "0") ?? 0.00))",
                                depositeComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allRechargeCommission ?? "0") ?? 0.00))",
                                pLComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allProfitCommission ?? "0") ?? 0.00))",
                                turnoverComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.allBetCommission ?? "0") ?? 0.00))",
                                isFirstCard: .constant(true)
                            )
                            
                            AgentReportDetailsCard(
                                titleText: mobileDirectMemberOverview.localizable,
                                totalComm: "",
                                commission: "\(viewModel.reportData?.directGroupNum ?? 0)",
                                turnover: "\(viewModel.reportData?.directChargeNum ?? 0)",
                                noOfMember: "\(viewModel.reportData?.directBetNum ?? 0)",
                                betCount: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directRechargeAmount ?? "0") ?? 0.00))",
                                deposite: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directProfitAmount ?? "0") ?? 0.00))",
                                totalTurnover: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directBetAmount ?? "0") ?? 0.00))",
                                depositeComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directRechargeCommission ?? "0") ?? 0.00))",
                                pLComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directProfitCommission ?? "0") ?? 0.00))",
                                turnoverComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.directBetCommission ?? "0") ?? 0.00))",
                                isFirstCard: .constant(false)
                            )
                            
                            AgentReportDetailsCard(
                                titleText: mobileNonDirectMemberOverview.localizable,
                                totalComm: "",
                                commission: "\(viewModel.reportData?.otherGroupNum ?? 0)",
                                turnover: "\(viewModel.reportData?.otherChargeNum ?? 0)",
                                noOfMember: "\(viewModel.reportData?.otherBetNum ?? 0)",
                                betCount: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherRechargeAmount ?? "0") ?? 0.00))",
                                deposite: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherProfitAmount ?? "0") ?? 0.00))",
                                totalTurnover: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherBetAmount ?? "0") ?? 0.00))",
                                depositeComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherRechargeCommission ?? "0") ?? 0.00))",
                                pLComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherProfitCommission ?? "0") ?? 0.00))",
                                turnoverComm: "\(Utilize.formatToCurrency(Double(viewModel.reportData?.otherBetCommission ?? "0") ?? 0.00))",
                                isFirstCard: .constant(false)
                            )
//                    }
                        Spacer()
                        
//                        if viewModel.reportData == nil {
//                            DataView(isEmpty: true, content: {})
//                                .padding(.top, UIScreen.screenHeight/5)
//                        }
                    }
                    .padding(.top, 16)
                }
            }
        }
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: mobileReportTitle.localizable) {
            presentationMode.wrappedValue.dismiss()
        })
        .navigationBarBackButtonHidden(true)
        .onAppear {
            viewModel.getProxyReport()
        }
    }
}

struct AgentReportView_Previews: PreviewProvider {
    static var previews: some View {
        AgentReportView()
    }
}

struct AgentReportDetailsCard: View {
    let titleText: String
    let totalComm: String
    let commission: String
    let turnover: String
    let noOfMember: String
    let betCount: String
    let deposite: String
    let totalTurnover: String
    let depositeComm: String
    let pLComm: String
    let turnoverComm: String
    @AppStorage("isDarkMode") private var isDarkMode = false
    @Binding var isFirstCard: Bool
    var body: some View {
        VStack {
           
            CustomText(titleText, textColor: .white, font: .interBold(size: 14))
                .frame(width: UIScreen.screenWidth - 32, height: 42)
                .background(isDarkMode ? Color.agentCardItemLinearGradient : Color.mainGradient)
            if isFirstCard {
                HStack {
                    CustomText(mobileTotalComm.localizable, textColor: .white, font: .interMedium(size: 14))
                    CustomText(totalComm, textColor: .white, font: .interBold(size: 14))
                }
                .frame(width: 190, height: 40)
                .background(.main)
                .cornerRadius(30)
            }
            HStack {
                AgentReportCardItem(titleText: mobileTeamSize.localizable, amount: "\(commission)", downTtitle: "", downSubtitle: "", isDown: false)

                AgentReportCardItem(titleText: mobileNoOfDepositor.localizable, amount: "\(turnover)", downTtitle: "", downSubtitle: "", isDown: false)
//                    .frame(width: (UIScreen.screenWidth - 70)/3)
//                Divider()
//                    .frame(minWidth: 1)
//                    .background(Color.divider)
                AgentReportCardItem(titleText: mobileNoOfBettors.localizable, amount: "\(noOfMember)", downTtitle: "", downSubtitle: "", isDown: false)
//                    .frame(width: (UIScreen.screenWidth - 70)/3)
            }
            .frame(width: UIScreen.screenWidth - 40, height: 57)
           
            HStack(spacing: 6) {
                AgentReportCardItem(titleText: mobileDepositAmount.localizable,
                                    amount: "\(betCount)" ,downTtitle: mobileDepositComm.localizable, downSubtitle: depositeComm, isDown: true)
//                .frame(width: (UIScreen.screenWidth - 70)/2)
                
                AgentReportCardItem(titleText: mobileYesterdayPl.localizable,
                                    amount: "\(deposite)", downTtitle: mobilePlComm.localizable, downSubtitle: pLComm, isDown: true)
                AgentReportCardItem(titleText: mobileTotalTurnover.localizable,
                                    amount: "\(totalTurnover)", downTtitle: mobileTurnoverComm.localizable, downSubtitle: turnoverComm, isDown: true)
//                .frame(width: (UIScreen.screenWidth - 70)/2)
            }
            .frame(width: UIScreen.screenWidth - 45, height: 100).padding(.bottom, 7)
            if isFirstCard {
                Spacer()
            }
        }
        .frame(width: UIScreen.screenWidth - 32, height: isFirstCard ? 280 : 220)
        .background(.agentCardBG)
        .overlay(
            Rectangle()
                .stroke(isDarkMode ? .clear : Color.textFieldBorder, lineWidth: 1).frame(width: UIScreen.screenWidth - 32, height: isFirstCard ? 280 : 221)
        )
        .padding(.top, 4)
        .padding(.bottom, isFirstCard ? 0 : 4)
    }
}

struct AgentReportCardItem: View {
    let titleText: String
    let amount: String
    let downTtitle: String
    let downSubtitle: String
    var fontTitle: Font = .system(size: 13, weight: .regular)
    var fontDetails: Font = .system(size: 15, weight: .medium)
    var isDown: Bool
//    var isNeedBottomView: Bool
    var body: some View {
        VStack(spacing: 5) {
            CustomText(titleText, textColor: .commonText, font: .interSemiBold(size: 12))
            CustomText(amount, textColor: .commonText, font: .interSemiBold(size: 12))
            if isDown {
                VStack(spacing: 5) {
                    CustomText(downTtitle, textColor: .white, font: .interRegular(size: 10))
                    CustomText(downSubtitle, textColor: .white, font: .interBold(size: 12))
                    
                }.frame(width: (UIScreen.screenWidth - 110)/3, height: 40)
                .background(.main)
                .cornerRadius(7)
            }
        } .frame(width: (UIScreen.screenWidth - 70)/3, height: isDown ? 100 : 57)
        .background(.agentReportitemBg)
    }
}
struct AgentReportShimmer: View {
    var body: some View {
            VStack(spacing: 16) {
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 156)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 156)
                
                ShimmerView()
                    .frame(width: UIScreen.screenWidth - 32, height: 156)
                
            }
            .padding(.top, 8)
//            .background(.inviteCodeCardBG)
//            .cornerRadius(16)
//            .overlay(
//                RoundedRectangle(cornerRadius: 16)
//                    .stroke(Color.textFieldBorder, lineWidth: 1)
//            )
    }
    
}
