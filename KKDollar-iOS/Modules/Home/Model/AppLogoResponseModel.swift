//
//  AppLogoResponseModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 25/08/23.
//

import Foundation

// MARK: - AppLogoResponseModel
struct AppLogoResponseModel: Codable {
    let msg: String
    let data: String?
    let code: Int
}
