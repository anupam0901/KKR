//
//  ServiceModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 18/8/23.
//

import Foundation

struct ServiceModel: Codable {
    let id: Int?
    let serviceName, serviceAccount: String?
    let serviceLink: String?
    let isEnabled: Bool?
    let logo: String?
    let isDeleted: Bool?
}
