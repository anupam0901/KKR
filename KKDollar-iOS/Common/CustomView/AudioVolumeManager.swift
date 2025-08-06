//
//  AudioVolumeManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 06/08/25.
//

public class AudioVolumeManager {
    
    public static let shared = AudioVolumeManager()
    public init() {}
    private let userDefaults = UserDefaults.standard
    
    var gameVoiceVolume: Float {
        get {
            return userDefaults.float(forKey: "gameVoiceVolume")
        } set {
            userDefaults.set(newValue, forKey: "gameVoiceVolume")
            userDefaults.synchronize()
        }
    }
    var gameSoundVolume: Float {
        get {
            return userDefaults.float(forKey: "gameSoundVolume")
        } set {
            userDefaults.set(newValue, forKey: "gameSoundVolume")
            userDefaults.synchronize()
        }
    }
    var gameVolumeSwitch: Bool {
        get {
            return userDefaults.bool(forKey: "gameVolumeSwitch")
        } set {
            userDefaults.set(newValue, forKey: "gameVolumeSwitch")
            userDefaults.synchronize()
        }
    }
}
enum UserPreferenceAudioVolumeKeys: String {
    case keyGameVoice
    case keyGameSound
}
