//
//  GameAudioVM.swift
//  BaccaratLiveStream
//
//  Created by Kamesh Bala on 28/09/23.
//

import Foundation

public class GameAudioVM {
    static let shared = GameAudioVM()
    private init() {}
    
    func playAudio(audioType: AudioType, sound: Sounds?, voice: Voices?, addInQueue: Bool, tableType: TableType = .baccarat) {
        switch audioType {
        case .voice:
            // Game Voices
            if let voice = voice {
                AudioManager.playSound(audioType: .voice, name: voice.rawValue, addInQueue: addInQueue, tableType: tableType)
            }
            
        case .sound:
            // Game Sounds
            if let sound = sound {
                AudioManager.playSound(audioType: .sound, name: sound.rawValue, addInQueue: addInQueue, tableType: tableType)
            }
        }
    }
    
    static func getVoiceByPoints(points: Int, gameId: Int = 101) -> Voices {
        var soundVoice = Voices.zeroPoint
        switch points {
        case 0:
            soundVoice = .zeroPoint
        case 1:
            soundVoice = (gameId == gameIdDragonTiger) ? .onePointD : .onePoint
        case 2:
            soundVoice = (gameId == gameIdDragonTiger) ? .twoPointsD : .twoPoints
        case 3:
            soundVoice  = (gameId == gameIdDragonTiger) ? .threePointsD : .threePoints
        case 4:
            soundVoice  = (gameId == gameIdDragonTiger) ? .fourPointsD : .fourPoints
        case 5:
            soundVoice  = (gameId == gameIdDragonTiger) ? .fivePointsD : .fivePoints
        case 6:
            soundVoice  = (gameId == gameIdDragonTiger) ? .sixPointsD : .sixPoints
        case 7:
            soundVoice  = (gameId == gameIdDragonTiger) ? .sevenPointsD : .sevenPoints
        case 8:
            soundVoice  = (gameId == gameIdDragonTiger) ? .eightPointsD : .eightPoints
        case 9:
            soundVoice  = (gameId == gameIdDragonTiger) ? .ninePointsD : .ninePoints
        case 10:
            soundVoice = .tenPointsD
        case 11:
            soundVoice = .elevenPointsD
        case 12:
            soundVoice = .twelvePointsD
        case 13:
            soundVoice = .thirteenPointsD
        default:
            soundVoice = .zeroPoint
            //  statusLabel.text = ""
        }
        return soundVoice
    }
}
