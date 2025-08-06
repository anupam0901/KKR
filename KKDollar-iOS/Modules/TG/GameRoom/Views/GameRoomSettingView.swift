//
//  GameRoomSettingView.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/4/25.
//

import SwiftUI

struct GameRoomSettingView: View {
    @EnvironmentObject var gameRoomVm: GameRoomViewModel
    @Binding var isOpen: Bool
    
    var onGameRulesClicked: (() -> Void)
    var videoOnOffAction: ((Bool) -> Void)
    var body: some View {
        VStack(spacing: 0) {
            CommonBottomSheetHeader(title: "Settings".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                isOpen = false
            })
            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)
            
            VStack(spacing: 16) {
                HStack {
                    CustomText("Sound Switch".localizable, textColor: .white, font: .system(size: 16, weight: .semibold))
                    Spacer()
                    ToggleButtonGameView(isActive: $gameRoomVm.isSoundActive) { isSoundActive in
                        if isSoundActive {
                            // Restore or set default sound volume
                            if AudioVolumeManager.shared.gameSoundVolume == 0 {
                                if let val = UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue) as? Float, val != 0 {
                                    AudioVolumeManager.shared.gameSoundVolume = val
                                } else {
                                    AudioVolumeManager.shared.gameSoundVolume = 0.5
                                }
                            }
                            // Restore or set default voice volume
                            if AudioVolumeManager.shared.gameVoiceVolume == 0 {
                                if let val = UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue) as? Float, val != 0 {
                                    AudioVolumeManager.shared.gameVoiceVolume = val
                                } else {
                                    AudioVolumeManager.shared.gameVoiceVolume = 0.5
                                }
                            }
                            gameRoomVm.selectedGameVoice = AudioVolumeManager.shared.gameSoundVolume
                            gameRoomVm.selectedSoundEffect = AudioVolumeManager.shared.gameVoiceVolume
                            AudioVolumeManager.shared.gameVolumeSwitch = true
                        } else {
                            // Turn off all volumes
                            gameRoomVm.selectedGameVoice = 0
                            gameRoomVm.selectedSoundEffect = 0
                            AudioVolumeManager.shared.gameVolumeSwitch = false
                            AudioVolumeManager.shared.gameSoundVolume = 0
                            AudioVolumeManager.shared.gameVoiceVolume = 0
                        }
                    }
                }
                .frame(height: 40)
                
                VolumeButton(title: "Game voice".localizable, volume: $gameRoomVm.selectedGameVoice) { newVolume in
                    if UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue) == nil {
                        AudioVolumeManager.shared.gameSoundVolume = 0.5
                        UserDefaults.standard.setValue(0.5, forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue)
                    } else {
                        AudioVolumeManager.shared.gameSoundVolume = newVolume
                        UserDefaults.standard.setValue(Float(newVolume), forKey: UserPreferenceAudioVolumeKeys.keyGameSound.rawValue)
                    }
                    
                    setSliderValues()
                }
                
                VolumeButton(title: "Sound Effect".localizable, volume: $gameRoomVm.selectedSoundEffect) { newVolume in
                    if UserDefaults.standard.object(forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue) == nil {
                        AudioVolumeManager.shared.gameVoiceVolume = 0.5
                        UserDefaults.standard.setValue(0.5, forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue)
                    } else {
                        AudioVolumeManager.shared.gameVoiceVolume = newVolume
                        UserDefaults.standard.setValue(Float(newVolume), forKey: UserPreferenceAudioVolumeKeys.keyGameVoice.rawValue)
                    }
                    setSliderValues()
                }
                HStack {
                    CustomText("Live Video".localizable, textColor: .white, font: .system(size: 16, weight: .semibold))
                    Spacer()
                    ToggleButtonGameView(isActive: $gameRoomVm.shouldVideoLoad) { isOn in
                        videoOnOffAction(isOn)
                    }
                }
                .frame(height: 40)
                HStack {
                    CustomText("Help".localizable, textColor: .white, font: .system(size: 16, weight: .semibold))
                    Spacer()
                    Image(.arrowRight)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle()) // ensure entire area is tappable
                .onTapGesture {
                    onGameRulesClicked()
                }
            }
            .padding(16)
            Spacer()
        }
        .background(.sheetsBg)
        .onAppear {
            gameRoomVm.selectedGameVoice = AudioVolumeManager.shared.gameVoiceVolume
            gameRoomVm.selectedSoundEffect = AudioVolumeManager.shared.gameSoundVolume
            // Determine switch state based on volume
            if AudioVolumeManager.shared.gameVoiceVolume > 0 || AudioVolumeManager.shared.gameSoundVolume > 0 {
                AudioVolumeManager.shared.gameVolumeSwitch = true
                gameRoomVm.isSoundActive = true
            } else {
                AudioVolumeManager.shared.gameVolumeSwitch = false
                gameRoomVm.isSoundActive = false
            }
            
            // Apply initial slider and switch values
            setSliderValues()
        }
    }

    private func setSliderValues() {
        if gameRoomVm.selectedGameVoice == 0 && gameRoomVm.selectedSoundEffect == 0 {
            gameRoomVm.isSoundActive = false
        } else {
            gameRoomVm.isSoundActive = true
        }
        // Save volumes asynchronously to AudioVolumeManager
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            AudioVolumeManager.shared.gameSoundVolume = gameRoomVm.selectedSoundEffect
            AudioVolumeManager.shared.gameVoiceVolume = gameRoomVm.selectedGameVoice
        }
    }
}

struct GameRulesSheetView: View {
    @EnvironmentObject var gameRoomVm: GameRoomViewModel
    @Binding var isOpen: Bool
    @Binding var imageString: String

    var body: some View {
        VStack(spacing: 16) {
            CommonBottomSheetHeader(title: "Settings".localizable, leadingIcon: nil, trailingIcon: .crossWithoutBg, leftIconAction: {}, rightIconAction: {
                    isOpen = false
                }
            )

            Divider().frame(height: 1.5).background(Color.goldenBright).padding(.horizontal, 14)

            ScrollView(showsIndicators: false) {
                if let imageURL = URL(string: imageString) {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                        case .failure:
                            Image(systemName: "xmark.octagon")
                                .foregroundColor(.red)
                        @unknown default:
                            EmptyView()
                        }
                    }
                } else {
                    ProgressView()
                }
            }
        }
        .background(.sheetsBg)
    }
}
