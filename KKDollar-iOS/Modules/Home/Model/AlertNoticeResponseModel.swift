//
//  AlertNoticeResponseModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 23/08/23.
//

import Foundation

// MARK: - AlertNoticeResponseModel
struct AlertNoticeResponseModel: Codable {
    let code: Int
    let data: [AlertNoticeData]
    let msg: String
}

// MARK: - AlertNoticeData
struct AlertNoticeData: Codable, Hashable {
    let id: Int
    let createTime, createBy, updateTime: String
    let title, introduction: String
    let url: String?
    let isShelves: Bool
    let showType: Int
    let updateBy: String?
}
