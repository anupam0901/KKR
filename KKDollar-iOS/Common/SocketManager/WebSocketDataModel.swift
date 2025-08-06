//
//  WebSocketDataModel.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 12/02/25.
//

import Foundation

// MARK: - WebSocketDataModel
enum SocketLobbyUnifiedData: Equatable {
    case tableInfo(TableInfo)
    case roundResult(RoundResult)
    case roundNum(RoundNum)
    case unknown
}

struct SocketTypeHeader: Decodable {
    let type: SocketResponseType
}

enum SocketResponseType: Int, Decodable {
    case gameData = 0     // Handles table_info, round_result, round_num
    case redEnvelope = 1  // Handles MessageData

    // Optional: Handle unexpected values
    case unknown = -1

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(Int.self)
        self = SocketResponseType(rawValue: rawValue) ?? .unknown
    }
}

struct SocketUnifiedMessage {
    let type: SocketResponseType
    let subType: SocketDataInfoType?
    let data: SocketLobbyUnifiedData
}

struct RedEnvResponseWrapper: Decodable {
    let type: Int
    let data: MessageData
}

struct GameResponseWrapper<T: Decodable>: Decodable {
    let type: Int
    let data: ResponseData<T>
}

enum SocketDataInfoType: String, Decodable {
    case tableInfo = "table_info"
    case roundResult = "round_result"
    case roundNum = "round_num"
    case unknown
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        self = SocketDataInfoType(rawValue: rawValue) ?? .unknown
    }
}

struct ResponseData<T: Decodable>: Decodable {
    let data: T
    let code: Int
    let type: String
    let respMsg: String
    let linkId: String
    enum CodingKeys: String, CodingKey {
        case data
        case code
        case type
        case respMsg = "resp_msg"
        case linkId
    }
}

// MARK: - TableInfo Models
struct TableInfo: Decodable, Equatable {
    let placeId: Int?
    let gameId: Int?
    let gameName: String?
    let tableNo: String?
    let bootNo: String?
    let roundNo: String?
    let betSecond: Int?
    let calcSecond: Int?
    let status: Int?
    let tableOnlineStatus: Int?

    enum Status: Int {
        case shuffling = 0         // Shuffling
        case startBetting = 1      // Start Betting
        case opening = 2           // Opening
        case settling = 4          // Settling
        case settled = -1          // Settled

        var description: String {
            switch self {
            case .shuffling: return "Shuffling"
            case .startBetting: return "Start Betting"
            case .opening: return "Opening"
            case .settling: return "Settling"
            case .settled: return "Settled"
            }
        }
    }

    var statusEnum: Status? {
        guard let status = status else { return nil }
        return Status(rawValue: status)
    }
}

struct RoundResult: Decodable, Equatable {
    let placeId: Int?
    let gameId: Int?
    let gameName: String?
    let tableNo: String?
    let bootNo: String?
    let roundNo: String?
    let player1: String?
    let playerPoint: Int?
    let banker1: String?
    let bankerPoint: Int?
    let dragon1: String?
    let tiger1: String?
    let dragonPoint: Int?
    let tigerPoint: Int?
    let result: String?
}

struct RoundNum: Decodable, Equatable {
    let placeId: Int?
    let gameId: Int?
    let tableNo: String?
    let roundNum: Int?
    let bankerNum: Int?
    let playerNum: Int?
    let tieNum: Int?
    let bankerPairNum: Int?
    let playerPairNum: Int?
    let lucky6Num: Int?
    let littleTigerNum: Int?
    let bigTigerNum: Int?
    let dragon7Num: Int?
    let bear8Num: Int?
    let contrastNum: Int?
    let tigerNum: Int?
    let dragonNum: Int?
    let pairNum: Int?
}

// Model for `type: 1` (Activity Information)
struct MessageData: Codable {
    let activityId: Int?
    let status: Int?
    let nextGameTime: Int?
    let beginTipTime: Int?
    let currentTimeStr: String?
}

extension Encodable {
    var asDictionary: [String: Any]? {
        do {
            let data = try JSONEncoder().encode(self)
            let jsonObject = try JSONSerialization.jsonObject(with: data, options: [])
            return jsonObject as? [String: Any]
        } catch {
            print("Error converting model to dictionary:", error)
            return nil
        }
    }
}
