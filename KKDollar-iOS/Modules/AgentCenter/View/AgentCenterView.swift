//
//  AgentCenterView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 15/09/23.
//

import SwiftUI

struct AgentCenterView: View {
    @StateObject var viewModel = AgentCenterViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
            ScrollView(showsIndicators: false) {
                if viewModel.isLoading {
                    AgentCenterShimmer()
                } else {
                    VStack(spacing: 24) {
                        topCardView
                        VStack {
                            HStack(spacing: 5) {
                                TextSwiftUI(title: mobileEligibleWithdrawalAmount.localizable, size: 14, color: .commonText, weight: .regular)
                                HStack(spacing: 0) {
                                    TextSwiftUI(title: (UserPreference.shared.getUserCurrencty()), size: 20, color: .commonText, weight: .bold)
                                    TextSwiftUI(title: viewModel.elegibleAmount, size: 20, color: .commonText, weight: .bold)
                                }
                            }
                            .padding(.top, 26)
                            .padding(.bottom, 10)
                            
                            Button {
                                viewModel.elegibleWithdrawAmount()
                            } label: {
                                CustomText(mobileReceive.localizable, textColor: .white, font: .interExtraBold(size: 16))
                                    .frame(width: UIScreen.screenWidth - 32, height: 46)
                            }
                            .frame(width: UIScreen.screenWidth - 32, height: 46)
                            .background((viewModel.elegibleAmount == "0.00") ? .gray : .main)
                            .cornerRadius(16, corners: [.bottomLeft, .bottomRight])
                            .disabled(viewModel.elegibleAmount == "0.00")
                        }
                        .frame(width: UIScreen.screenWidth - 32)
                        .background(Color.agentCardBG)
                        .cornerRadius(16)
                        .shadow(color: Color.gray.opacity(0.5), radius: 5, y: 4)
                        
                        AgentServiceView(viewModel: viewModel)
                        myTeamView
                    }
                    .frame(width: UIScreen.screenWidth - 16)
                    .padding(.bottom, 16)
                }
            }
            .padding(.top, 10)
        }
        .titleNav(title: mobileAgentCenter.localizable)
//        .navigationBarItems(leading: CustomBackButtonHeaderView(title: mobileAgentCenter.localizable) {
//            presentationMode.wrappedValue.dismiss()
//        })
//        .navigationBarBackButtonHidden(true)
        .onAppear {
            if UserDataManager.shared.isUserLoggedIn() {
                if !viewModel.isFetched {
                    viewModel.getAgentCenterData()
                    viewModel.isFetched = true
                }
            }
        }
    }
    
    var topCardView: some View {
        ZStack {
            Image(.agentCenterCard)
                .resizable()
                .scaledToFit()
                .frame(width: UIScreen.screenWidth - 32)
            HStack {
                VStack(spacing: 16) {
                    VStack(spacing: 12) {
                        HStack {
                            TextSwiftUI(title: mobileToday.localizable, size: 14, color: .gray, weight: .regular, textAlignment: .leading).padding(.trailing, 4)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            TextSwiftUI(title: (UserPreference.shared.getUserCurrencty()), size: 18, color: .green, weight: .bold)
                            TextSwiftUI(title: viewModel.agentCenterModel?.commission ?? "0.00", size: 18, color: .commonText, weight: .bold)
                            Spacer()
                        }
                    }
                    
                    VStack(spacing: 12) {
                        HStack {
                            TextSwiftUI(title: mobileYesterday.localizable, size: 14, color: .gray, weight: .regular)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            TextSwiftUI(title: (UserPreference.shared.getUserCurrencty()), size: 18, color: .green, weight: .bold)
                            TextSwiftUI(title: viewModel.agentCenterModel?.yesterdayCommission ?? "0.00", size: 18, color: .commonText, weight: .bold)
                            Spacer()
                        }
                    }
                    VStack(spacing: 12) {
                        HStack {
                            TextSwiftUI(title: mobileThisWeek.localizable, size: 14, color: .gray, weight: .regular)
                            Spacer()
                        }
                        HStack(spacing: 0) {
                            TextSwiftUI(title: (UserPreference.shared.getUserCurrencty()), size: 18, color: .green, weight: .bold)
                            TextSwiftUI(title: viewModel.agentCenterModel?.thisWeekCommission ?? "0.00", size: 18, color: .commonText, weight: .bold)
                            Spacer()
                        }
                    }
                }
                .padding(.leading, 32)
                .padding(.trailing, 32)
                Spacer()
            }
            .padding(.top, 10)
            .padding(.bottom, 10)
            
        }
    }
    var myTeamView: some View {
        VStack {
            HStack {
                CustomText(mobileMyTeam.localizable, textColor: Color.unselectedFixTabText, font: .interBold(size: 18))
                Spacer()
            }
            .padding(.leading, 16)
            VStack {
                HStack {
                    AgentMyTeamIteamDetails(titleText: mobileDepositToday.localizable, amount: viewModel.agentCenterModel?.rechargeAmount ?? "0.00")
                        .frame(width: (UIScreen.screenWidth - 64)/2)
                    Divider()
                        .padding(.vertical, 16)
                    AgentMyTeamIteamDetails(titleText: mobileValidBetToday.localizable, amount: viewModel.agentCenterModel?.betAmount ?? "0.00")
                        .frame(width: (UIScreen.screenWidth - 64)/2)
                    Divider()
                        .padding(.vertical, 16)
//                    AgentMyTeamIteamDetails(titleText: mobileYesterdayPl.localizable, amount: viewModel.agentCenterModel?.yesterdayProfitAmount ?? "0.00")
//                        .frame(width: (UIScreen.screenWidth - 64)/3)
                }
                .frame(width: UIScreen.screenWidth - 40, height: 100)
                .padding(.bottom, 16)
                .padding(.top, 16)
                HStack {
                    CustomText(mobileNewAddedToday.localizable, textColor: .commonText, font: .interRegular(size: 14))
                        .padding(.leading, 16)
                    
                    Spacer()
                    CustomText("\(viewModel.agentCenterModel?.newNum ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                        .padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 64, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .padding(.bottom, 10)
                HStack {
                    CustomText(mobileTodayActiveMember.localizable, textColor: .commonText, font: .interRegular(size: 14))
                        .padding(.leading, 16)
                    Spacer()
                    CustomText("\(viewModel.agentCenterModel?.activePlayersToday ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                        .padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 64, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .padding(.bottom, 10)

                HStack {
                    CustomText(mobileTotalNumbersOfTeam.localizable, textColor: .commonText, font: .interRegular(size: 14))
                        .padding(.leading, 16)
                    Spacer()
                    CustomText("\(viewModel.agentCenterModel?.allGroupNum ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                        .padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 64, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .padding(.bottom, 10)
                
                HStack {
                    CustomText(mobileNumberOfSubordinates.localizable, textColor: .commonText, font: .interRegular(size: 14))
                        .padding(.leading, 16)
                    Spacer()
                    CustomText("\(viewModel.agentCenterModel?.directGroupNum ?? 0)", textColor: .commonText, font: .interBold(size: 18))
                        .padding(.trailing, 16)
                }
                .frame(width: UIScreen.screenWidth - 64, height: 46)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.textFieldBorder, lineWidth: 1)
                )
                .padding(.bottom, 10)
            }
            .frame(width: UIScreen.screenWidth - 32)
            .background(Color.agentCardBG)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.textFieldBorder, lineWidth: 1)
            )
        }
    }
    
}
struct AgentHeaderItemView: View {
    let amount: String
    let details: String
    var body: some View {
        VStack {
            Text(amount)
                .font(.system(size: 18, weight: .semibold))
                .padding(5)
                .foregroundColor(Color.white)
            
            Text(details)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(Color.white)
        }
        .frame(width: (UIScreen.screenWidth - 60)/3)
    }
}

struct AgentServiceView: View {
    let viewModel: AgentCenterViewModel
    var body: some View {
            HStack {
                Spacer()
                NavigationLink(destination: {
                    AgentOpenAccountView().environmentObject(viewModel)
                }, label: {
                    AgentServiceDetailsView(imageName: "InviteCode", titleText: mobileInviteCode.localizable, iconBG: Color.inviteCodeBG)
                }).padding(.top, 8)
                
                NavigationLink(destination: {
                    AgentPerformanceView().environmentObject(viewModel)
                }, label: {
                    AgentServiceDetailsView(imageName: "Performance", titleText: mobilePerformance.localizable, iconBG: Color.performanceBG)
                }).padding(.top, 8)
                
                NavigationLink(destination: {
                    AgentReportView().environmentObject(viewModel)
                }, label: {
                    AgentServiceDetailsView(imageName: "Report", titleText: mobileReport.localizable, iconBG: Color.reportBG)
                }).padding(.top, 8)
                
                NavigationLink(destination: {
                    AgentIntroductionView().environmentObject(viewModel)
                }, label: {
                    AgentServiceDetailsView(imageName: "Introduction", titleText: mobileIntroduction.localizable, iconBG: Color.introductionBG)
                }).padding(.top, 8)
                Spacer()
            }
            .frame(width: UIScreen.screenWidth - 32)
            .background(Color.agentCardBG)
            .cornerRadius(16)
            .shadow(color: Color.gray.opacity(0.5), radius: 5, y: 4)
    }
}

struct AgentServiceDetailsView: View {
    let imageName: String
    let titleText: String
    let iconBG: Color
    var body: some View {
        VStack {
            Image(imageName)
                .background(
                    Circle()
                        .fill(iconBG)
                        .frame(width: 50, height: 50)
                )
                .padding(.bottom, 6)
            CustomText(titleText, textColor: .commonText, font: .interRegular(size: 12))
        }
        .padding(.top, 16)
        .padding(.bottom, 16)
        .frame(width: (UIScreen.screenWidth - 64)/4)
        
    }
}

struct AgentMyTeamIteamDetails: View {
    let titleText: String
    let amount: String
    var font: Font = .system(size: 15, weight: .regular)
    var body: some View {
        VStack {
            Text(titleText)
                .font(font)
                .foregroundColor(Color.commonText)
                .multilineTextAlignment(.center)
            HStack(spacing: 0) {
                TextSwiftUI(title: (UserPreference.shared.getUserCurrencty()), size: 18, color: .green, weight: .bold)
                TextSwiftUI(title: amount, size: 18, color: .commonText, weight: .bold)
                    .padding(.top, 2)
            }
        }
        .padding(10)
    }
}
struct AgentCenterShimmer: View {
    var body: some View {
        GeometryReader { proxy in
            VStack {
                ShimmerView()
                    .frame(height: 200)
                
                ShimmerView()
                    .frame(height: 100)
                
                ShimmerView()
                    .frame(height: 100)
                
                ShimmerView()
                    .frame(height: 300)
                }
            .padding(.horizontal, Dimens.largePadding)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
            }
        }
    }
