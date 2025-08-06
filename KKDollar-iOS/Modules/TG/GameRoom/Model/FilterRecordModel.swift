//
//  FilterRecordModel.swift
//  Pods
//
//  Created by iOSBhadresh on 13/05/25.
//

struct GameFilterListInfo {
    var id: String
    let name: String
    var sDate: String = ""
    var eDate: String = ""
    var index: Int = 0
}

// MARK: - FilterGameListResponse
struct FilterGameListResponse: Codable {
    let datas: [FilterGameModel]?
    let code: Int?
    let message: String?
}
struct FilterGameModel: Codable {
    let gameID: Int?
    let name: String?
    
    enum CodingKeys: String, CodingKey {
        case gameID = "gameId"
        case name
    }
}

// MARK: - FilterTableListResponse
struct FilterTableListResponse: Codable {
    let datas: [FilterTableModel]?
    let code: Int?
    let message: String?
}

struct FilterTableModel: Codable {
    let gameTableInfoVo: FilterGameTableInfoVo?
    
    enum CodingKeys: String, CodingKey {
        case gameTableInfoVo
    }
}

// MARK: - FilterGameTableInfoVo
public struct FilterGameTableInfoVo: Codable {
    let createdBy, updatedBy, createdTime, updatedTime: String?
    let tableID: Int?
    let languageCode: String?
    let name: String?
    let placeID: Int?
    let placeName: String?
    let playType: Int?
    public let gameID: Int?
    public let gameName, tableNo, tableColor: String?
    let resolutions: [VideoResolution]?
    var liveURL: String {
        if let video = resolutions?.first(where: { $0.resolution?.contains("480") == true }) {
            return video.liveURL ?? ""
        } else if let firstVideo = resolutions?.first {
            return firstVideo.liveURL ?? ""
        } else {
            return ""
        }
    }

    let videoType: String?
    public let appIconThree: String?
    let status: Int?
    public let appIcon, pcIcon: String?
    let freeStatus: Int?
    let tableResultType: Int?
    let tableLimit: Double?
    enum CodingKeys: String, CodingKey {
        case createdBy, updatedBy, createdTime, updatedTime
        case tableID = "tableId"
        case languageCode, name
        case placeID = "placeId"
        case placeName
        case appIconThree
        case gameID = "gameId"
        case gameName, tableNo, tableColor
        case resolutions
        case status, appIcon, pcIcon, freeStatus, tableResultType, tableLimit
        case videoType
        case playType
    }
}

// MARK: - FilterCurrencyListResponse
struct FilterCurrencyListResponse: Codable {
    let datas: [FilterCurrencyModel]?
    let code: Int?
    let message: String?
}

// MARK: - DataElement
struct FilterCurrencyModel: Codable {
    let currencyCode, currencyName, symbol: String?
    let currencyIcon: String?
}
