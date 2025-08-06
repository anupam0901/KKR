//
//  TGTitleChip.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 21/4/25.
//

import SwiftUI

struct TGTitleChip: View {
    var gameId: String
    var isSelected: Bool = false
    var body: some View {
        HStack {
            if getTitle().0 != "" {
                Image(getTitle().0)
                    .resizable()
                    .frame(width: 23, height: 23)
            }
            CustomText(getTitle().1, textColor: isSelected ? .white : .main, font: .interBold(size: 12))
        }
        .padding(EdgeInsets(top: 5, leading: 7, bottom: 5, trailing: 7))
        .background(
            RoundedRectangle(cornerRadius: 10)
                .inset(by: 0.5)
                .stroke(Color.main, lineWidth: 1)
        )
        .background(isSelected ? Color.main : Color.commonBg)
        .cornerRadius(10)
    }
    
    func getTitle() -> (String, String) {
        if gameId == gameIdBaccarat.description {
            if isSelected {
                return ("BaccaratIcon", "Baccarat".localizable)
            } else {
                return ("BaccaratIcon1", "Baccarat".localizable)
            }
        } else if gameId == gameIdDragonTiger.description {
            if isSelected {
                return ("dragonTigerIcon", "Dragon Tiger".localizable)
            } else {
                return ("dragonTigerIcon1", "Dragon Tiger".localizable)
            }
        } else {
            return ("", "--")
        }
    }
}
