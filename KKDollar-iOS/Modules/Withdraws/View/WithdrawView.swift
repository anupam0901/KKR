//
//  WithdrawView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 19/9/23.
//

import SwiftUI

struct WithdrawView: View {
    @StateObject var viewModel = WithdrawViewModel()
    @StateObject var bankCardVM = BankCardViewModel()
    @StateObject var addressVM = WithdrawAddressViewModel()
    @EnvironmentObject var memberViewModel: MemberViewModel
    @StateObject var mainViewModel = MainViewModel()
    @EnvironmentObject var homeViewModel: HomeViewModel
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var alertManager: GlobalAlertManager
    @State private var isPushToAddBank = false
    @State var showAddAddress: Bool = false
    @State var showAddBankCard: Bool = false
    @State var isBankCardDropDown = false
    @State var indexTabBar: Int = 0
    @State var openSecurityCenter: Bool = false
    @State var openBankcardView: Bool = false
    @State var tabBarList: [String] = []
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea(.keyboard)
            VStack(alignment: .leading, spacing: 0) {
                FixedSegmentView(
                    index: $indexTabBar,
                    items: tabBarList)
                .padding(.vertical, Dimens.mediumPadding)
                TabView(selection: $indexTabBar) {
                    ForEach(Array(tabBarList.enumerated()), id: \.element) { index, items in
                        if items == mobileWithdraw.localizable {
                            self.manuualWithdrawView
                                .tag(index)
                        } else if items == mobileCryptoWithdraw.localizable {
                            self.cryptoWithdrawView
                                .tag(index)
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .ignoresSafeArea(.keyboard)
                .padding(.horizontal, Dimens.largePadding)
            }
        }
//        .onTapGesture {
//            Utilize.hideKeyboard()
//        }
        .background(NavigationLink("", destination: SecurityCenterView(isFromSettings: .constant(false)), isActive: $openSecurityCenter))
        .background(NavigationLink("", destination: AddBankCardView {
            bankCardVM.isFetched = false
        }, isActive: $openBankcardView))
        .overlay(
            dropDownView
        )
        .titleNav(title: mobileWithdraw.localizable)
        .onAppear {
            getConfigWithdrawTab()
        }
        .onDisappear {
            viewModel.resetManualWithdrawField()
            viewModel.resetCryptoWithdrawField()
        }
    }
    
    func getConfigWithdrawTab() {
        var list: [String] = []
        if Configuration.isDepositConfigBankcardActive {
            list.append(mobileWithdraw.localizable)
        }
        if Configuration.isDepositConfigVirtualCoinActive {
            list.append(mobileCryptoWithdraw.localizable)
        }
        tabBarList = list
    }
}
