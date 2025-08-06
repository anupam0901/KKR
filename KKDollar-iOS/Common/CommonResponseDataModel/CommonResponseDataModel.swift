//
//  CommonResponseDataModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 17/08/23.
//

import Foundation

struct ApiResponseDataModel<T: Codable>: Codable {
    let message: String
    let code: Int
    let datas: T?
    
    enum CodingKeys: String, CodingKey {
        case datas
        case code
        case message
    }

}

struct DataListing<T: Codable>: Codable {
    let code, count: Int?
    let data: T?
}

struct CommonBlankDataModel: Codable {
    let data: String
}

/// For text Field input type
enum TextFieldType {
    case emailOrPhone
    case email
    case password
    case normal
    case mobileNo
    case otp
    case withTrailingButton
}
