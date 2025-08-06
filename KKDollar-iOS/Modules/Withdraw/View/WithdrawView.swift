//
//  WithdrawView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 19/9/23.
//

import SwiftUI

struct WithdrawView: View {
    
    @ObservedObject var viewModel = WithdrawViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State var isPushToAddBank = false
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading) {
                    Text("amount_withdraw_available".localizable)
                        .foregroundColor(Color.agencyReportContent)
                        .font(.system(size: 14))
                    HStack {
                        Text("\(viewModel.eligibleWithdrawAmount)")
                            .foregroundColor(Color.blue)
                            .font(.system(size: 14))
                            .padding()
                            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 50, maxHeight: 50, alignment: .leading)
                    }
                    .background(Color(hex: "e7ecfd"))
                }
                
                WithdrawTextField(title: "withdraw_amount",
                                  text: $viewModel.withdrawAmount, placeholder: "please_enter_the_withdrawal_amount", titleColor: Color.agencyReportContent)
                WithdrawTextField(title: "withdrawal_account",
                                  text: $viewModel.withdrawAcc, placeholder: "no_withdrawal_account", titleColor: Color.agencyReportContent, rightIcon: true, disable: true)
                .onTapGesture {
                    let account = viewModel.withdrawAcc.replace(target: " ", withString: "")
                    if account.isEmpty == false {
                        
                    } else {
                        isPushToAddBank = true
                    }
                }
                
                Button {
                    isPushToAddBank = true
                } label: {
                    Text("go_to_add_bank_card".localizable)
                        .foregroundColor(Color(hex: "5A88F7"))
                        .font(.system(size: 14))
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 30, maxHeight: 30, alignment: .trailing)
                }

                WithdrawTextField(title: "withdrawal_password",
                                  text: $viewModel.withdrawPassword, placeholder: "enter_the_6digit_withdrawal_password", titleColor: Color.agencyReportContent)
                
                NavigationLink {
                    SecurityCenterView()
                } label: {
                    Text("go_to_set_transaction_password".localizable)
                        .foregroundColor(Color(hex: "5A88F7"))
                        .font(.system(size: 14))
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 30, maxHeight: 30, alignment: .trailing)
                }
 
               footerView
                Spacer()
            }
            .padding(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            
            NavigationLink(destination: AddBankCardView(), isActive: $isPushToAddBank) {
                EmptyView()
            }.hidden()
        }
        
        .navigationBarItems(leading: CustomBackButtonHeaderView(title: "withdraw".localizable) {
            presentationMode.wrappedValue.dismiss()
        })
        .navigationBarBackButtonHidden(true)
    }
    
    var footerView: some View {
        VStack {
            Spacer()
            Text("reminder_check_payee_information".localizable)
                .foregroundColor(Color.red)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
            Spacer()
            
            Button {
         
            } label: {
                ZStack {
                    Image("common_btn_361x72")
                        .resizable()
                        .frame(height: 80)
                    Text("confirm_modification".localizable)
                        .foregroundColor(Color.white)
                    
                }.padding(EdgeInsets(top: 20, leading: 16, bottom: 0, trailing: 16))
            }
        }
    }
}

struct WithdrawView_Previews: PreviewProvider {
    static var previews: some View {
        WithdrawView()
    }
}
