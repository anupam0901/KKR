//
//  TabbarData.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 29/8/23.
//

import Foundation

// MARK: - VersionData
struct VersionData: Codable {
    let msg: String?
    let data: [VersionModel]?
    let code: Int?
}

struct VersionModel: Codable {
    let id: Int?
    let versionNumber: String?
    let remark: String?
    let downloadUrl: String?
    let terminalType: Int?
    let isForced: Int?
}
