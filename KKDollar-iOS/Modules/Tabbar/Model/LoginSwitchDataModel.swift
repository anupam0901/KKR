//
//  LoginSwitchDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 04/10/23.
//

import Foundation

struct LoginSwitchDataModel: Codable {
    let accountLogin: Bool?
    let phoneLogin: Bool?
    let phoneLoginWay: String?
}
