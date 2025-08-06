//
//  ChipsModels.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 03/07/25.
//

import Foundation

struct CasinoChip: Identifiable, Equatable, Hashable {
    var id: Int { value }
    var image: String!
    var slandingImage: String!
    var value: Int!
    init(image: String!, slandingImage: String!, value: Int!) {
        self.image = image
        self.slandingImage = slandingImage
        self.value = value
    }
    static func == (lhs: CasinoChip, rhs: CasinoChip) -> Bool {
        return lhs.image == rhs.image && lhs.value == rhs.value
    }
}

struct ChipStack: Equatable {
    var chip: CasinoChip
    var chipView: UIImageView // Frame
    var isDraw = false
    init(chip: CasinoChip, chipView: UIImageView) {
        self.chip = chip
        self.chipView = chipView
        chipView.tag = 786786
        chipView.isUserInteractionEnabled = false
    }
    static func == (lhs: ChipStack, rhs: ChipStack) -> Bool {
        return lhs.chip == rhs.chip && lhs.chipView == rhs.chipView
    }
}

// Delete once integrating API

class CasinoChips {
    static let shared = CasinoChips()
    private init() {}
    
    // swiftlint:disable function_body_length
    func fetchAllChips(currency: String) -> [CasinoChip] {
        if currency == "KHR" {
            let casinoChips = [
                CasinoChip(image: "icon_chips_500",
                           slandingImage: "icon_chips_s_500",
                           value: 500),                            // 500
                CasinoChip(image: "icon_chips_1k",
                           slandingImage: "icon_chips_s_1k",
                           value: 1000),                            // 1000
                CasinoChip(image: "icon_chips_2k",
                           slandingImage: "icon_chips_s_2k",
                           value: 2000),                            // 2000
                CasinoChip(image: "icon_chips_5k",
                           slandingImage: "icon_chips_s_5k",
                           value: 5000),                            // 5000
                CasinoChip(image: "icon_chips_10k",
                           slandingImage: "icon_chips_s_10k",
                           value: 10000),                            // 10000
                CasinoChip(image: "icon_chips_20k",
                           slandingImage: "icon_chips_s_20k",
                           value: 20000),                            // 20000
                CasinoChip(image: "icon_chips_50k",
                           slandingImage: "icon_chips_s_50k",
                           value: 50000),                            // 50000
                CasinoChip(image: "icon_chips_100k",
                           slandingImage: "icon_chips_s_100k",
                           value: 100000),                            // 100000
                CasinoChip(image: "icon_chips_200k",
                           slandingImage: "icon_chips_s_200k",
                           value: 200000),                            // 200000
                CasinoChip(image: "icon_chips_1m",
                           slandingImage: "icon_chips_s_1m",
                           value: 1000000),                            // 1000000
                CasinoChip(image: "icon_chips_5m",
                           slandingImage: "icon_chips_s_5m",
                           value: 5000000),                            // 5000000
                CasinoChip(image: "icon_chips_10m",
                           slandingImage: "icon_chips_s_10m",
                           value: 10000000),                            // 10000000
                CasinoChip(image: "icon_chips_20m",
                           slandingImage: "icon_chips_s_20m",
                           value: 20000000),                            // 20000000
                CasinoChip(image: "icon_chips_50m",
                           slandingImage: "icon_chips_s_50m",
                           value: 50000000),                            // 50000000
                CasinoChip(image: "icon_chips_100m",
                           slandingImage: "icon_chips_s_100m",
                           value: 100000000),                            // 100000000
                CasinoChip(image: "icon_chips_200m",
                           slandingImage: "icon_chips_s_200m",
                           value: 200000000),                            // 200000000
                CasinoChip(image: "icon_chips_500m",
                           slandingImage: "icon_chips_s_500m",
                           value: 500000000),                            // 500000000
                CasinoChip(image: "icon_chips_1b",
                           slandingImage: "icon_chips_s_1b",
                           value: 1000000000),                            // 1000000000
                CasinoChip(image: "icon_chips_5b",
                           slandingImage: "icon_chips_s_5b",
                           value: 5000000000)                            // 5000000000
            ]
            return casinoChips
        }
        let casinoChips = [
            CasinoChip(image: "icon_chips_1",
                       slandingImage: "icon_chips_s_1",
                       value: 1),                                // 1
            CasinoChip(image: "icon_chips_2",
                       slandingImage: "icon_chips_s_2",
                       value: 2),                                // 2
            CasinoChip(image: "icon_chips_5",
                       slandingImage: "icon_chips_s_5",
                       value: 5),                                // 5
            CasinoChip(image: "icon_chips_10",
                       slandingImage: "icon_chips_s_10",
                       value: 10),                              // 10
            CasinoChip(image: "icon_chips_20",
                       slandingImage: "icon_chips_s_20",
                       value: 20),                              // 20
            CasinoChip(image: "icon_chips_50",
                       slandingImage: "icon_chips_s_50",
                       value: 50),                              // 50
            CasinoChip(image: "icon_chips_100",
                       slandingImage: "icon_chips_s_100",
                       value: 100),                            // 100
            CasinoChip(image: "icon_chips_200",
                       slandingImage: "icon_chips_s_200",
                       value: 200),                            // 200
            CasinoChip(image: "icon_chips_500",
                       slandingImage: "icon_chips_s_500",
                       value: 500),                            // 500
            CasinoChip(image: "icon_chips_1k",
                       slandingImage: "icon_chips_s_1k",
                       value: 1000),                            // 1000
            CasinoChip(image: "icon_chips_2k",
                       slandingImage: "icon_chips_s_2k",
                       value: 2000),                            // 2000
            CasinoChip(image: "icon_chips_5k",
                       slandingImage: "icon_chips_s_5k",
                       value: 5000),                            // 5000
            CasinoChip(image: "icon_chips_10k",
                       slandingImage: "icon_chips_s_10k",
                       value: 10000),                            // 10000
            CasinoChip(image: "icon_chips_20k",
                       slandingImage: "icon_chips_s_20k",
                       value: 20000),                            // 20000
            CasinoChip(image: "icon_chips_50k",
                       slandingImage: "icon_chips_s_50k",
                       value: 50000),                            // 50000
            CasinoChip(image: "icon_chips_100k",
                       slandingImage: "icon_chips_s_100k",
                       value: 100000),                            // 100000
            CasinoChip(image: "icon_chips_200k",
                       slandingImage: "icon_chips_s_200k",
                       value: 200000),                            // 200000
            CasinoChip(image: "icon_chips_1m",
                       slandingImage: "icon_chips_s_1m",
                       value: 1000000),                            // 1000000
            CasinoChip(image: "icon_chips_5m",
                       slandingImage: "icon_chips_s_5m",
                       value: 5000000),                            // 5000000
            CasinoChip(image: "icon_chips_10m",
                       slandingImage: "icon_chips_s_10m",
                       value: 10000000),                            // 10000000
            CasinoChip(image: "icon_chips_20m",
                       slandingImage: "icon_chips_s_20m",
                       value: 20000000),                            // 20000000
            CasinoChip(image: "icon_chips_50m",
                       slandingImage: "icon_chips_s_50m",
                       value: 50000000),                            // 50000000
            CasinoChip(image: "icon_chips_100m",
                       slandingImage: "icon_chips_s_100m",
                       value: 100000000),                            // 100000000
            CasinoChip(image: "icon_chips_200m",
                       slandingImage: "icon_chips_s_200m",
                       value: 200000000),                            // 200000000
            CasinoChip(image: "icon_chips_500m",
                       slandingImage: "icon_chips_s_500m",
                       value: 500000000),                            // 500000000
            CasinoChip(image: "icon_chips_1b",
                       slandingImage: "icon_chips_s_1b",
                       value: 1000000000),                            // 1000000000
            CasinoChip(image: "icon_chips_5b",
                       slandingImage: "icon_chips_s_5b",
                       value: 5000000000)                            // 5000000000
        ]
        return casinoChips
    }
}
