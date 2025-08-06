//
//  VipTableCell.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 14/12/23.
//

import SwiftUI

struct VipTableCell: View {
    var title: String
    var isHeader: Bool = false
    var body: some View {
        Text(title)
            .font(.custom("PingFang SC", size: isHeader ? 10 : 12))
            .multilineTextAlignment(.center)
            .foregroundColor(isHeader ? Color.vipHead : .black)
            .frame(maxWidth: .infinity)
            .frame(height: isHeader ? 50 : 55)
            .background(Color.white)
    }
}
