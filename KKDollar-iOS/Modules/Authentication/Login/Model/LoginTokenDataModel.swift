//
//  LoginDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 15/08/23.
//

import Foundation

// MARK: - LoginTokenDetails
struct LoginTokenDetails: Codable {
    let accessToken, refreshToken: String
}

struct LoginModel: Codable {
    let accessToken: String?
    let refreshToken: String?
    let firstTime: Bool?
    let expiresIn: String?
    let tokenType: String?
    let tfaFlag: Bool?

    enum CodingKeys: String, CodingKey {

        case accessToken
        case refreshToken
        case firstTime
        case expiresIn
        case tokenType
        case tfaFlag
    }
}

struct AccLoginUserInfo: Codable {
    let userName: String?
    let password: String?
}
struct MobLoginUserInfo: Codable {
    let mobile: String?
    let password: String?
}
struct UserCredentials: Codable {
    let mobile: String?
    let userName: String?
}
