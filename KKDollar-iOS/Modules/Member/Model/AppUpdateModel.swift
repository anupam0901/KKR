//
//  AppUpdateModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 1/9/23.
//

import Foundation

struct AppUpdateModel: Codable {
    let version, displayVersion, updateContent, downloadUrl, mobileOs : String?
    let isForceUpdate: Bool?

    enum CodingKeys: String, CodingKey {
        case version, displayVersion, updateContent, downloadUrl, mobileOs
        case isForceUpdate
    }
}
