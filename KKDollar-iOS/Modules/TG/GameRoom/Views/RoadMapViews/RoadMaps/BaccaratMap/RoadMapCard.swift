//
//  RoadMapCard.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 07/07/25.
//

import SwiftUI

struct RoadMapCard: View {
    var mapType: RoadMapType
    @ObservedObject var dataItem: BigRoadMapDataKK
    var boxWidth: CGFloat
    var isTie: Bool
    var body: some View {
        VStack {
            let imageName = isTie ? (dataItem.name ?? "").replacingOccurrences(of: "T", with: "") : (dataItem.name ?? "")
            if  mapType == .breadPlate {
                if let gifName = dataItem.animalIcon {
                    GIFImageView(gifName: gifName, size: CGSize(width: boxWidth, height: boxWidth))
                        .frame(width: boxWidth * 0.85, height: boxWidth * 0.85)
                        .padding(0.5)
                } else {
                    ZStack {
                        Image(imageName)
                            .resizable()
                            .scaledToFit()
                            .padding(0.5)
                        CustomText(dataItem.bpTitle, textColor: .white, font: .interBold(size: 10), align: .center)
                    }
                }
            } else {
                ZStack {
                    Image(imageName)
                        .resizable()
                        .scaledToFit()
                        .padding(0.5)
                    if isTie {
                        CustomText("\(dataItem.tieCount)", textColor: Color(hex: "018700"), font: .interBold(size: boxWidth * 0.6), align: .center)
                    }
                }
            }
        }
    }
}
struct BlinkingImage: View {
    var onAnimationEnd: (() -> Void)?
    let imageName: String
    let duration: Double = 0.4
    @State private var isVisible = true
    var bpTitle: String
    @Binding var startBlinking: Bool
    @State private var blinkCount = 0
    @State private var timer: Timer?
    var body: some View {
        ZStack {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .padding(0.5)
                .opacity(isVisible ? 1 : 0)
            if !bpTitle.isEmpty {
                CustomText(bpTitle, textColor: .white, font: .interBold(size: 10), align: .center)
            }
        }
        .onAppear {
            if startBlinking {
                self.beginBlinking()
            } else {
                stopBlinking()
            }
        }
        .onDisappear {
            stopBlinking()
        }
    }
    private func beginBlinking() {
        stopBlinking()
        blinkCount = 0
        isVisible = true
        timer = Timer.scheduledTimer(withTimeInterval: duration, repeats: true) { _ in
            isVisible.toggle()
            blinkCount += 1
            if blinkCount >= 11 {
                stopBlinking()
                onAnimationEnd?()
            }
        }
    }
    private func stopBlinking() {
        timer?.invalidate()
        timer = nil
        isVisible = false
    }
}
