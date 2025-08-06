//
//  WalletListModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 13/9/23.
//

import Foundation

struct WalletListModel: Codable {
    let venueCode: String?
    let balance: Double?
    let sort: Int?
    let appImage: String?
    let walletNameEn, walletName: String?
}
