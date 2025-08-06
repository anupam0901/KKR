//
//  Niuhand.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 12/07/25.
//
import SwiftUI
struct NiuHandMap: View {
    let headers = ["B".localizable, "P1".localizable, "P2".localizable, "P3".localizable]
    let rounds = 10
    let gridData: [[NiuNiuCell]] = [
        [.dealer("NB", false), .player("NB", true), .player("NN", true), .player("B1", true)],
        [.dealer("NN", true), .player("B5", false), .player("B8", false), .player("B2", false)],
        [.dealer("B5", true), .player("B2", false), .player("B4", false), .player("B4", false)],
        [.dealer("B1", false), .player("B9", true), .player("B6", true), .player("B1", true)],
        [.dealer("NB", false), .player("B3", true), .player("NN", true), .player("B4", true)],
        [.dealer("B4", false), .player("B6", true), .player("NN", true), .player("B8", true)],
        [.dealer("NB", false), .player("NB", true), .player("NN", true), .player("B1", true)],
        [.dealer("NB", false), .player("NB", true), .player("NN", true), .player("B1", true)]
    ]
    
    var body: some View {
        HStack(spacing: 0) {
            // Header
            GeometryReader { geometry in
                let cellHeight = geometry.size.height / CGFloat(headers.count)
                let cellWidth = geometry.size.width
                
                VStack(spacing: 0) {
                    ForEach(headers, id: \.self) { header in
                        VStack(spacing: 0) {
                            CustomText(header, textColor: .white, font: .interBold(size: 12))
                                .frame(width: cellWidth, height: cellHeight)
                                .border(Color.black, width: 0.3)
                        }.background(header == "B".localizable ? Color.red : .blue)
                    }
                }
            }
            .background(.green)
            .frame(width: 30)
            .clipped()
            GeometryReader { geometry in
                let cellWidth = geometry.size.width / CGFloat(8)
                let cellHeight = geometry.size.height / CGFloat(headers.count)
                HStack(spacing: 0) {
                    ForEach(0..<gridData.count, id: \.self) { col in
                        VStack(spacing: 0) {
                            ForEach(0..<gridData[col].count, id: \.self) { row in
                                NiuNiuCellView(cell: gridData[col][row])
                                    .frame(width: cellWidth, height: cellHeight)
                                    .border(Color.black, width: 0.3)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 2)
        .padding(.top, 5)
        .padding(.bottom, 10)
    }
}

enum NiuNiuCell {
    case dealer(String, Bool)
    case player(String, Bool)
}

struct NiuNiuCellView: View {
    let cell: NiuNiuCell
    var body: some View {
        switch cell {
        case .dealer(let text, let isWin):
            GeometryReader { geo in
                VStack(spacing: 0) {
                    // Top Section
                    ZStack {
                        Color(hex: "FFDDDD")
                        CustomText(text, textColor: isWin ? Color.red : .black, font: .interMedium(size: 9))
                    }
                    .frame(height: geo.size.height * 0.65)
                    // Bottom Section
                    ZStack {
                        isWin ? Color.red : Color.white.opacity(0.85)
                        if isWin {
                            CustomText("WIN".localizable, textColor: .white, font: .interMedium(size: 9))
                        }
                    }
                    .frame(height: geo.size.height * 0.35)
                }
            }
        case .player(let text, let isWin):
            let backgroundColor = isWin ? Color(hex: "0085FF") : Color(hex: "D9D9D9")
            GeometryReader { geo in
                VStack(spacing: 0) {
                    // Top Section
                    ZStack {
                        Color(hex: "CDE7FF")
                        CustomText(text, textColor: isWin ? Color.blue : .black, font: .interMedium(size: 9))
                    }
                    .frame(height: geo.size.height * 0.65)
                    // Bottom Section
                    ZStack {
                        backgroundColor
                        if isWin {
                            CustomText("WIN".localizable, textColor: .white, font: .interMedium(size: 9))
                        }
                    }
                    .frame(height: geo.size.height * 0.35)
                }
            }
        }
        
    }
}
