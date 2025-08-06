//
//  WithdrawViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 19/9/23.
//

import Foundation

class WithdrawViewModel: ObservableObject {

    @Published var eligibleWithdrawAmount = 0
    @Published var withdrawAmount = ""
    @Published var withdrawAcc = (UserDataManager.shared.getUserData()?.realName ?? "") + (UserDataManager.shared.getUserData()?.account ?? "")
    @Published var withdrawPassword = ""
    
    func validateTextField() -> String {
        if withdrawAmount.count == 0 {
            return "withdrawal_amount_must_fill"
        } else if withdrawAcc.count == 0 {
            return "please_select_a_withdrawal_bank_card"
        } else if withdrawPassword.count == 0 {
            return "withdrawal_password_must_fill"
        } else if eligibleWithdrawAmount == 0 {
            return "no_withdraw_amount_available"
        } else {
            return ""
        }
    }
}
