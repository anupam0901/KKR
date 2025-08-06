//
//  GameRoomVM+FilterAPI.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 10/07/25.
//

extension GameRoomViewModel {
    func updateWinningBets(from resultCodes: String, isFirstTime: Bool = false) {
        var names: [String] = []

        if selectedtable?.table.gameID == GameType.dragonTiger.rawValue { // Dragon Tiger
            let audioTriggers: [Character: (voice: Voices, sideEffect: () -> Void)] = [
                "1": (.tigerWin, { self.isBankerWin = true }),
                "4": (.dragonWin, { self.isPlayerWin = true }),
                "5": (.pairs, {}),
                "7": (.suitedPairs, { self.isTie = true })
            ]
            
            if self.selectedtable?.info.tableResultType ?? 0 != 2, isFirstTime == false {
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .dragonD, addInQueue: true)
                let voice = GameAudioVM.getVoiceByPoints(points: playerPoints, gameId: Int(selectedtable?.table.gameID ?? 0))
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
            }
            
            if self.selectedtable?.info.tableResultType ?? 0 != 2, isFirstTime == false {
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .tigerD, addInQueue: true)
                let voice = GameAudioVM.getVoiceByPoints(points: bankersPoints, gameId: Int(selectedtable?.table.gameID ?? 0))
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
            }
            for code in resultCodes {
                switch code {
                case "1":
                    names.append("TIGER")
                case "4":
                    names.append("DRAGON")
                case "5":
                    names.append("PAIR")
                case "7":
                    names.append("FLUSH PAIR")
                    names.append("TIE")
                default:
                    break
                }
                if let (voice, effect) = audioTriggers[code] {
                    effect()
                    if !isFirstTime {
                        GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
                    }
                }
            }
        } else if selectedtable?.table.gameID == GameType.baccarat.rawValue { // Baccarat
            let baccaratMapping: [Character: String] = [
                "1": "PLAYER",
                "4": "BANKER",
                "5": "PLAYER PAIR",
                "8": "BANKER PAIR",
                "7": "TIE",
                "a": "LUCKY 6",
                "b": "LUCKY 6",
                "i": "SMALL TIGER",
                "h": "BIG TIGER",
                "d": "BEAR 8",
                "c": "DRAGON 7",
                "e": "CONTRAST",
                "f": "CONTRAST",
                "g": "CONTRAST"
            ]
            
            let audioTriggers: [Character: (voice: Voices, sideEffect: () -> Void)] = [
                "1": (.playerWin, { self.isPlayerWin = true }),
                "4": (.bankerWin, { self.isBankerWin = true }),
                "5": (.playerPair, {}),
                "8": (.bankerPair, {}),
                "7": (.tie, { self.isTie = true }),
                "a": (.lucky, {}),
                "b": (.lucky, {}),
                "i": (.smallTiger, {}),
                "h": (.bigTiger, {}),
                "d": (.bear, {}),
                "c": (.dragon, {}),
                "e": (.contrast, {}),
                "f": (.contrast, {}),
                "g": (.contrast, {})
            ]
            if self.selectedtable?.info.tableResultType ?? 0 != 2, isFirstTime == false {
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .banker, addInQueue: true)
                let voice = GameAudioVM.getVoiceByPoints(points: bankersPoints, gameId: Int(selectedtable?.table.gameID ?? 0))
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
            }
            if self.selectedtable?.info.tableResultType ?? 0 != 2, isFirstTime == false {
                // player Points Sound
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: .player, addInQueue: true)
                let voice = GameAudioVM.getVoiceByPoints(points: playerPoints, gameId: Int(selectedtable?.table.gameID ?? 0))
                GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
            }
            for code in resultCodes {
                if let name = baccaratMapping[code] {
                    names.append(name)
                }
                
                if let (voice, effect) = audioTriggers[code] {
                    effect()
                    if !isFirstTime {
                        GameAudioVM.shared.playAudio(audioType: .voice, sound: nil, voice: voice, addInQueue: true)
                    }
                }
            }
        }

        winningBetNames = Set(names)
        startBlinking()
//        playWinningAudio(for: resultCodes, isFirstTime: isFirstTime)
    }

    func startBlinking() {
        blinkTimer?.invalidate()
        blinkTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { _ in
            DispatchQueue.main.async {
                self.blinkTrigger.toggle()
            }
        }
    }
    
    func stopBlinking() {
        self.winningBetNames.removeAll()
        self.blinkTrigger = false
        self.blinkTimer?.invalidate()
        self.blinkTimer = nil
    }

    func resetCardImage() {
        showOpenCard = false
        // close and clear after 1s
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [self] in
            playerCardImage1 = ""
            playerCardImage2 = ""
            playerCardImage3 = ""
            isAddCardPlayer = false
            bankerCardImage1 = ""
            bankerCardImage2 = ""
            bankerCardImage3 = ""
            isAddCardBanker = false
            playerPoints = 0
            bankersPoints = 0
            isPlayerWin = false
            isBankerWin = false
            isTie = false
        }
    }
    
    func showCardResult(_ type: String, _ result: String, point: Int, isSound: Bool = true) {
        switch type {
        case "dragon1", "DRAGON1":
            playerCardImage1 = result
            playerPoints = point
        case "tiger1", "TIGER1":
            bankerCardImage1 = result
            bankersPoints = point
        case "player1":
            playerCardImage1 = result
            playerPoints = point
        case "player2":
            playerCardImage2 = result
            playerPoints = point
        case "player3":
            playerCardImage3 = result
            playerPoints = point
        case "banker1":
            bankerCardImage1 = result
            bankersPoints = point
        case "banker2":
            bankerCardImage2 = result
            bankersPoints = point
        case "banker3":
            bankerCardImage3 = result
            bankersPoints = point
        default:
            break
        }
        
        if !type.isEmpty {
            if isSound {
                GameAudioVM.shared.playAudio(audioType: .sound, sound: .openpoke, voice: nil, addInQueue: true)
            }
        }
    }

    func showToastStatus(_ message: String = "", statusType: TypeStatus = .none, isSound: Bool = true) {
        isShowToast = true
        var delayDuration: TimeInterval = 2.0
        self.toastTypetoastType = statusType
        switch statusType {
        case .startBet:
            self.toastStatus = BettingToastModel(bgImage: .statusStartBet, title: "Start betting".localizable)
            if isSound {
                GameAudioVM.shared.playAudio(audioType: .voice,
                                             sound: nil,
                                             voice: (selectedtable?.table.gameID == Int32(GameType.dragonTiger.rawValue)) ? .placeYourBetStartD :  .placeYourBetStart,
                                             addInQueue: true)
            }
        case .stopBet:
            self.toastStatus = BettingToastModel(bgImage: .statusStopBet, title: "Stop betting".localizable)
            if isSound {
                GameAudioVM.shared.playAudio(audioType: .voice,
                                             sound: nil,
                                             voice: (selectedtable?.table.gameID == Int32(GameType.dragonTiger.rawValue)) ? .stopBetD : .stopBet, addInQueue: true)
            }
        case .payout:
            delayDuration = 4
            self.toastStatus = BettingToastModel(bgImage: .statusPayoutBg, title: message)
        case .none:
            self.toastStatus = BettingToastModel(bgImage: .statusViewBG, title: message)
        }
        if isShowToast {
            DispatchQueue.main.asyncAfter(deadline: .now() + delayDuration) {
                self.isShowToast = false
                self.toastStatus = nil
            }
        }
    }
}
