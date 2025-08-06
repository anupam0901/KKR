//
//  EventModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 10/8/23.
//

import Foundation

// MARK: - EventModel
struct EventModel: Codable {
    let id: Int?
    let name: String?
    let activeType: Int?
    let mainTitle: String?
    let periodType: Int?
    let activityTimeStart, activityTimeEnd: String?
    let appMainPic, appListPic: String?
    let activeDetail: String?
}

// MARK: - PictureList
struct PictureList: Codable {
    let createTime, updateTime: String?
    let id, activityID, imgType, languageType: Int?
    let imgURL: String?
    let forwardURL: String?
    let startTime, endTime: String?
    let clientType: Int?
    let displayStatus: Int?

    enum CodingKeys: String, CodingKey {
        case createTime, updateTime, id, clientType
        case activityID = "activityId"
        case imgType, languageType
        case imgURL = "imgUrl"
        case forwardURL = "forwardUrl"
        case startTime, endTime, displayStatus
    }
}
