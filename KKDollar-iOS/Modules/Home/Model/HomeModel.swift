//
//  HomeModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation

struct GamePlatformModel: Codable, Hashable, Identifiable {
    var uid: UUID
    let id: Int?
    let icon: String?
    let name: String?
    let gameCategoriesId: Int?
    let currency: String?
    let integrationRate: Int?
    var items: [Items]
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.uid = (try? container.decode(UUID.self, forKey: .uid)) ?? UUID()
        self.id = (try? container.decode(Int.self, forKey: .id))
        self.icon = try container.decode(String.self, forKey: .icon)
        self.name = try container.decode(String.self, forKey: .name)
        self.gameCategoriesId = try container.decode(Int.self, forKey: .gameCategoriesId)
        self.currency = try container.decodeIfPresent(String.self, forKey: .currency)
        self.integrationRate = try container.decodeIfPresent(Int.self, forKey: .integrationRate)
        self.items = try container.decode([Items].self, forKey: .items)
    }

    init(uid: UUID = UUID(), id: Int, icon: String, name: String, gameCategoriesId: Int? = nil, currency: String? = nil, integrationRate: Int?, items: [Items]) {
        self.uid = uid
        self.id = id
        self.icon = icon
        self.name = name
        self.gameCategoriesId = gameCategoriesId
        self.items = items
        self.currency = currency
        self.integrationRate = integrationRate
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(id)
    }
    
    static func == (lhs: GamePlatformModel, rhs: GamePlatformModel) -> Bool {
        return lhs.id == rhs.id
    }
}

struct Items: Codable, Hashable, Identifiable {
    var uuid: UUID = UUID()
    let id, gameCategoryID, gameVenueID: Int?
    let gameVenueCode, platformName: String
    let appIconURL: String?
    let gameMode: Bool
    let status: Int?
    let sort: Int?
    let allowedLandscape: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case gameCategoryID = "gameCategoryId"
        case gameVenueID = "gameVenueId"
        case gameVenueCode, platformName
        case appIconURL = "appIconUrl"
        case gameMode, status, sort, allowedLandscape
    }
    
    var identifiableID: UUID {
        return id.map { UUID(uuidString: String($0)) ?? uuid } ?? uuid
    }
    
    var uid: UUID {
        return identifiableID
    }
}

// MARK: - SubGameListingModel
struct SubGameListingModel: Codable {
    let count: Int?
    let code: Int?
    let data: [SubGameModel]?
}

// MARK: - SubGameModel
struct SubGameModel: Codable, Hashable, Identifiable {
    let gameType, gameTypeName, gameName: String?
    let gameIcon: String?
    let gameCode: String?
    let gameVenueID: Int?
    let gameVenueCode: String?
    let gameEnable, gameSort, id: Int?
    let allowedLandscape: Bool

    enum CodingKeys: String, CodingKey {
        case gameType, gameTypeName, gameName, gameIcon, gameCode
        case gameVenueID = "gameVenueId"
        case gameVenueCode, gameEnable, gameSort, id, allowedLandscape
    }
}

// MARK: - BannerModel
struct BannerModel: Codable {
    var isRedirect: Bool?
    var redirectTypeID, activityType, timeLimitType: Int?
    var carouselImagePath: String?
    var removedTime: String?
    var carouselAreaID: Int?
    var addedTime, redirectTypeDesc, activityName, carouselName: String?
    var redirectURL: String?
    
    enum CodingKeys: String, CodingKey {
        case isRedirect
        case redirectTypeID = "redirectTypeId"
        case activityType, timeLimitType, carouselImagePath, removedTime
        case carouselAreaID = "carouselAreaId"
        case addedTime, redirectTypeDesc, activityName, carouselName
        case redirectURL = "redirectUrl"
    }
}

// MARK: - ImageInfo
struct ImageInfo: Codable {
    let imagePath, languageCode: String?
}

// MARK: - AnnouncementModel
struct AnnouncementModel: Codable, Hashable {
    let id: Int?
    let createdTime, updatedTime, createdBy, updatedBy: String?
    var title: String?
    var merchantID: Int?
    var content, languageCode: String?
    var isEnabled, sort, recipientType: Int?
    var contentAttr: AttributedString?

    enum CodingKeys: String, CodingKey {
        case id, createdTime, updatedTime, createdBy, updatedBy, title
        case merchantID = "merchantId"
        case content, languageCode, isEnabled, sort, recipientType
    }
}

struct GamesList {
    let name: String
    let imageName: ImageResource
}

// MARK: - HomeBottomImageModel
struct HomeBottomImageModel {
    var recharges, gamePlatforms: [String]?
    var contacts: [Contact]?
}

// MARK: - Contact
struct Contact: Codable {
    let logo, link: String?
}

public struct QueryMerchantGameModel: Codable, Hashable, Identifiable {
    public let id: Int?
    public let createdTime, updatedTime, createdBy, updatedBy: String?
    public let onlyID, merchantID: Int?
    public let merchantCode: String?
    public let tableNo: [String]?
    public let status: Int?
    public let currency: String?
    public let integrationRate: Int?
    public let appIcon, pcIcon: String?
    public let name: String?

    enum CodingKeys: String, CodingKey {
        case id, createdTime, updatedTime, createdBy, updatedBy
        case onlyID = "onlyId"
        case merchantID = "merchantId"
        case merchantCode, tableNo, status, currency, integrationRate, appIcon, pcIcon, name
    }
}
