//
//  LanguageListModel.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 20/08/24.
//

import Foundation

struct LanguageListModel : Codable {
    let id: Int?
    let langId: Int?
    let languageCode: String?
    let languageName: String?
    let languageIcon: String?

    enum CodingKeys: String, CodingKey {
        case id
        case langId
        case languageCode
        case languageName
        case languageIcon
    }
}
