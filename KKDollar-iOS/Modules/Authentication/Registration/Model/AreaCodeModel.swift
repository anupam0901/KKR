//
//  AreaCodeModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 15/08/23.
//

import Foundation

// MARK: - Phone number country picker Data Model

struct AreaCodeModel: Codable {
    let flag: String
    let areaCode: String
    let en: String
}
struct CountryCodeModel: Codable {
    let code: String?
    let country: String?
    let countryId: Int?
    let isSend: Int?

    enum CodingKeys: String, CodingKey {

        case code
        case country
        case countryId
        case isSend
    }

}
