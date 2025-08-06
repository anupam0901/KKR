//
//  ChipsUtils.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 04/07/25.
//
import Foundation
import SwiftUI
final class ChipsUtils {
    
    static var modifiedStack: [CasinoChip] = []
    
    static func checkChipExistRange(chipValue: Int) -> [CasinoChip] {
        var returnValue: (isExist: Bool, (value: Int, imgName: String))!
        switch chipValue {
        case 1:
            returnValue = (true, (1, "1"))
        case   2 ..< 5:
            returnValue = (true, (2, "2"))
        case   5 ..< 10:
            returnValue = (true, (5, "5"))
        case  10 ..< 20:
            returnValue = (true, (10, "10"))
        case  20 ..< 50:
            returnValue = (true, (20, "20"))
        case  50 ..< 100:
            returnValue = (true, (50, "50"))
        case 100 ..< 200:
            returnValue = (true, (100, "100"))
        case 200 ..< 500:
            returnValue = (true, (200, "200"))
        case 500 ..< 1_000:
            returnValue = (true, (500, "500"))
        case   1_000 ..< 2_000:
            returnValue = (true, (1_000, "1k"))
        case   2_000 ..< 5_000:
            returnValue = (true, (2_000, "2k"))
        case   5_000 ..< 10_000:
            returnValue = (true, (5_000, "5k"))
        case  10_000 ..< 20_000:
            returnValue = (true, (10_000, "10k"))
        case  20_000 ..< 50_000:
            returnValue = (true, (20_000, "20k"))
        case  50_000 ..< 100_000:
            returnValue = (true, (50_000, "50k"))
        case 100_000 ..< 200_000:
            returnValue = (true, (100_000, "100k"))
        case 200_000 ..< 1_000_000:
            returnValue = (true, (200_000, "200k"))
        case   1_000_000 ..< 5_000_000:
            returnValue = (true, (1_000_000, "1m"))
        case   5_000_000 ..< 10_000_000:
            returnValue = (true, (5_000_000, "5m"))
        case  10_000_000 ..< 20_000_000:
            returnValue = (true, (10_000_000, "10m"))
        case  20_000_000 ..< 50_000_000:
            returnValue = (true, (20_000_000, "20m"))
        case  50_000_000 ..< 100_000_000:
            returnValue = (true, (50_000_000, "50m"))
        case 100_000_000 ..< 200_000_000:
            returnValue = (true, (100_000_000, "100m"))
        case 200_000_000 ..< 500_000_000:
            returnValue = (true, (200_000_000, "200m"))
        case 500_000_000 ..< 1_000_000_000:
            returnValue = (true, (500_000_000, "500m"))
        case   1_000_000_000 ..< 5_000_000_000:
            returnValue = (true, (1_000_000_000, "1b"))
        case   5_000_000_000:
            returnValue = (true, (5_000_000_000, "5b"))
        default:
            returnValue = (false, (0, "0"))
        }
        
        if returnValue.isExist {
            let chip = CasinoChip(
                image: "icon_chips_\(returnValue.1.imgName)",
                slandingImage: "icon_chips_s_\(returnValue.1.imgName)",
                value: returnValue.1.value
            )
            modifiedStack.append(chip)
            _ = checkChipExistRange(chipValue: chipValue - returnValue.1.value)
        }
        return modifiedStack
    }
    
    static func stack(for amount: Int) -> [CasinoChip] {
        modifiedStack.removeAll()
        _ = checkChipExistRange(chipValue: amount)
        let out = modifiedStack
        modifiedStack.removeAll()
        return out
    }
    static func getChips(currency: String = "USD") -> String {
        if let chipsFromAPI = UserDefaults.standard.string(forKey: "\(currency)_chipsFromAPI"),
           !chipsFromAPI.trimmingCharacters(in: .whitespaces).isEmpty {
            return chipsFromAPI
        }

        return currency == "KHR"
            ? "500,1000,2000,5000,10000,20000,50000,100000"
            : "1,2,5,10,20,50,100,200,500,1000"
    }
}

struct CoinAnimationConfig {
    let selectedChip: CasinoChip?
    let chipPositions: [CasinoChip.ID: CGPoint]
    var currentBets: [String: [CasinoChip]]
    let betArea: String
    let targetPoint: CGPoint
    let gameRoomVM: GameRoomViewModel
    let commit: (_ updated: [String: [CasinoChip]]) -> Void
}
@MainActor
struct CoinAnimator {
    static func animate(using cfgInput: CoinAnimationConfig) {
        var cfg = cfgInput
        guard let chip = cfg.selectedChip,
              let origin = cfg.chipPositions[chip.id] else { return }

        let alreadyPlaced = cfg.currentBets[cfg.betArea]?.isEmpty == false
        let newTotal = (cfg.currentBets[cfg.betArea] ?? []).reduce(0) { $0 + $1.value } + chip.value

        // Commit the bet *immediately* so the total appears instant
        cfg.currentBets[cfg.betArea, default: []].insert(chip, at: 0)
        cfg.commit(cfg.currentBets)

        // Create the flying coin overlay
        let flying = AnimatingCoin(
            chip: chip,
            currentPosition: origin,
            targetPosition: cfg.targetPoint,
            showLabel: !alreadyPlaced,
            totalValue: newTotal
        )
        cfg.gameRoomVM.animatingCoins.append(flying)

        withAnimation(.easeOut(duration: 0.35)) {
            if let idx = cfg.gameRoomVM.animatingCoins.firstIndex(where: { $0.id == flying.id }) {
                cfg.gameRoomVM.animatingCoins[idx].currentPosition = cfg.targetPoint
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            Task { @MainActor in
                cfg.gameRoomVM.animatingCoins.removeAll { $0.id == flying.id }
            }
        }

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
extension UserDefaults {
    func saveChipValues(_ values: [Int], for currency: String) {
        set(values, forKey: ChipStorageKeys.selectedChipsKey(for: currency))
    }

    func loadChipValues(for currency: String) -> [Int]? {
        return array(forKey: ChipStorageKeys.selectedChipsKey(for: currency)) as? [Int]
    }
}
enum ChipStorageKeys {
    static func selectedChipsKey(for currency: String) -> String {
        return "SelectedChips_\(currency)"
    }
}
