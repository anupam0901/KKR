//
//  VerificationSwitchDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 04/10/23.
//

import Foundation
struct VerificationSwitchDataModel: Codable {
    let passwordSwitch: Bool?
    let verificationCode: Bool?
    let accountSwitch: Bool?
}
