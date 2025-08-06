//
//  OddsManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//

@MainActor
struct OddsManager {
    private var vm: GameRoomViewModel
    
    init(viewModel: GameRoomViewModel) {
        self.vm = viewModel
    }
    let playNameToOddsKeys: [String: [String]] = [
        "banker": ["banker"],
        "banker free": ["bankerFree"],
        "player": ["player"],
        "tie": ["tie"],
        "b pair": ["bankerPair"],
        "banker pair": ["bankerPair"],
        "p pair": ["playerPair"],
        "player pair": ["playerPair"],
        "lucky 6": ["lucky6_1", "lucky6_2"],
        "lucky6 1": ["lucky6_1"],
        "lucky6 2": ["lucky6_2"],
        "small tiger": ["smallTiger"],
        "big tiger": ["bigTiger"],
        "dragon7": ["dragon7"],
        "bear8": ["bear8"],
        "contrast": ["contrast1", "contrast2", "contrast3"],
        "contrast1": ["contrast1"],
        "contrast2": ["contrast2"],
        "contrast3": ["contrast3"],
        "dragon": ["dragon"],
        "tiger": ["tiger"],
        "pair": ["pair"],
        "flush pair": ["flushPair"]
    ]
    private func oddsDict(from odds: PBOdds, gameType: GameType) -> [String: Double] {
        switch gameType {
        case .baccarat:
            return [
                "banker": odds.banker,
                "bankerFree": odds.bankerFree,
                "player": odds.player,
                "tie": odds.tie,
                "bankerPair": odds.bankerPair,
                "playerPair": odds.playerPair,
                "lucky6_1": odds.lucky61,
                "lucky6_2": odds.lucky62,
                "smallTiger": odds.smallTiger,
                "bigTiger": odds.bigTiger,
                "dragon7": odds.dragon7,
                "bear8": odds.bear8,
                "contrast1": odds.contrast1,
                "contrast2": odds.contrast2,
                "contrast3": odds.contrast3
            ]
        case .dragonTiger:
            return [
                "dragon": odds.dragon,
                "tiger": odds.tiger,
                "pair": odds.pair,
                "flushPair": odds.flushPair,
                "tie": odds.flushPair
            ]
        }
        
    }
  
    // Fill up Odds from api
    func updateOddsText<T: BetRepresentable>(for bets: [T]) {
        guard let gameType = GameType(rawValue: self.vm.selectedtable?.table.gameID ?? 101) else {
            return
        }
        guard let playType = self.vm.selectedtable?.table.playType else {
            return
        }
        guard let odds = self.vm.selectedOddsList.first(where: { $0.playType == playType }) else {
            return
        }
        
        let oddsDict = self.oddsDict(from: odds, gameType: gameType)
        
        var newMap: [String: String] = [:]
        
        for bet in bets {
            let key = bet.playName.lowercased()
            let oddsKeys = playNameToOddsKeys[key] ?? [key.camelCased()]
            
            let results: [String] = oddsKeys.compactMap { oddsKey in
                if oddsKey == "banker" {
                    let val = self.vm.selectedComm == 0 ? oddsDict["banker"] : oddsDict["bankerFree"]
                    return val.map { "1:\(format(odds: $0))" }
                } else if let value = oddsDict[oddsKey] {
                    return "1:\(format(odds: value))"
                } else {
                    return nil
                }
            }
            
            if results.isEmpty {
                newMap[bet.playName] = Array(repeating: "1:0", count: oddsKeys.count).joined(separator: "/")
            } else {
                let combined = results.joined(separator: "/")
                newMap[bet.playName] = combined
            }
        }
        
        self.vm.oddsTextMap = newMap
    }

    // To update the UI of Odds in Bet area
    func getOddsText<T: BetRepresentable>(for bet: T) -> String {
        guard let gameType = GameType(rawValue: self.vm.selectedtable?.table.gameID ?? 101),
              let playType = self.vm.selectedtable?.table.playType,
              let odds = self.vm.selectedOddsList.first(where: { $0.playType == playType }) else {
            // If missing any, show placeholder instead of "-"
            return getOddsPlaceholder(for: bet)
        }
        
        let oddsDict = oddsDict(from: odds, gameType: gameType)
        let key = bet.playName.lowercased()
        let oddsKeys = playNameToOddsKeys[key] ?? [key.camelCased()]
        
        let results: [String] = oddsKeys.compactMap { oddsKey in
            if oddsKey == "banker" {
                let val = self.vm.selectedComm == 0 ? oddsDict["banker"] : oddsDict["bankerFree"]
                return val.map { "1:\(format(odds: $0))" }
            } else if let value = oddsDict[oddsKey] {
                return "1:\(format(odds: value))"
            } else {
                return nil
            }
        }
        
        if results.isEmpty {
            return getOddsPlaceholder(for: bet)
        } else {
            return results.joined(separator: "/")
        }
    }

    private func format(odds: Double) -> String {
        if odds == floor(odds) {
            return String(format: "%.0f", odds)
        } else {
            return String(format: "%.2f", odds)
        }
    }
    
    // Placeholder for odds while api calling
    func getOddsPlaceholder<T: BetRepresentable>(for bet: T) -> String {
        let key = bet.playName.lowercased()
        let oddsKeys = playNameToOddsKeys[key] ?? [key.camelCased()]
        
        // Repeat "1:0" for each oddsKey and join with "/"
        return Array(repeating: "1:0", count: oddsKeys.count).joined(separator: "/")
    }
    
    // To change banker odds
    func updateBankerDisplay(useBankerFree: Bool) {
        guard let odds = self.vm.bacOddsVo else { return }

        if useBankerFree {
            self.vm.oddsDisplayText = odds.bankerFree.map { "\($0)" } ?? "-"
        } else {
            self.vm.oddsDisplayText = odds.banker.map { "\($0)" } ?? "-"
        }

        self.vm.objectWillChange.send() // trigger UI refresh
    }
}
