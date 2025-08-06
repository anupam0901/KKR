//
//  RollingVIew.swift
//  KKDollar-iOS
//
//  Created by lyborey on 22/9/23.
//

import SwiftUI

struct RollingView: View {
    @StateObject private var rollingVM = RollingViewModel()
    @ObservedObject var memberVM = MemberViewModel()
    @EnvironmentObject var mainVM: MainViewModel
    
    @State private var isDetail: Bool = false
    let userMoney = UserDataManager.shared.getUserMoney()
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()            
                VStack(spacing: 15) {
                    Spacer()
                    Image(.rollingImg)
                        .resizable()
                        .scaledToFit()
                    
                    CustomText(Utilize.formatToCurrency(Double(userMoney?.washCode ?? "") ?? 0), font: .interBold(size: 42))
                    
                    Spacer()
                    CustomButton(title: mobileWithdraw.localizable, isDisabled: Float(userMoney?.washCode ?? "0.00") == 0) {
                        rollingVM.receiveRollingAmount {
                            memberVM.getUserMoneyData { data in
                                if let chipMoneyStr = Float(data?.washCode ?? "0.00") {
                                    if chipMoneyStr > 0 {
                                        mainVM.isRedDotRolling = true
                                    } else {
                                        mainVM.isRedDotRolling = false
                                    }
                                }
                            }
                        }
                    }
                    CustomButton(title: mobileDetail.localizable, isOutline: true, bgColor: .btnBG) {
                        isDetail = true
                    }
                    .background(NavigationLink("", destination: RollingDetailView().environmentObject(rollingVM), isActive: $isDetail))
                }
                .padding(Dimens.largePadding)
            }
        .titleNav(title: mobileRolling.localizable)
    }
}

struct RollingView_Previews: PreviewProvider {
    static var previews: some View {
        RollingView()
    }
}
