//
//  CryptoModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 26/9/24.
//

import Foundation

struct CoinCurrencyModel: Codable, Hashable {
    let coinId: String?
    let coinName: String?
    let protocols: [ProtocolAddressModel]?
}

struct ProtocolAddressModel: Codable, Hashable {
    let protocolId, protocolName, walletAddress, walletAddressId: String?
    let singleMinPayout, singleMaxPayout, singleMinReceive, singleMaxReceive: Double?
}
