//
//  VolumeButton.swift
//  KKDollar-iOS
//
//  Created by Sok Pich on 7/7/25.
//
import SwiftUI

struct VolumeButton: View {
    let title: String
    @Binding var volume: Float  // Range from 0.0 to 1.0
    var onVolumeChange: ((Float) -> Void)?

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                CustomText(title, textColor: .white, font: .system(size: 16, weight: .semibold), align: .leading)
                    .frame(width: geometry.size.width * 0.3, alignment: .leading)

                HStack(spacing: 12) {
                    Image(.volumeMuteIcon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)

                    Slider(value: $volume, in: 0...1, onEditingChanged: { _ in
                        onVolumeChange?(volume)
                    })
                    .tint(Color.goldenBright)

                    Image(.volumeUnMuteIcon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                }
                .frame(width: geometry.size.width * 0.7)
            }
        }
        .frame(height: 40)
    }
}
