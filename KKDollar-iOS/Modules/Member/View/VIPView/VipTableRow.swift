//
//  VipTableRow.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 14/12/23.
//

import SwiftUI

struct VipTableRow: View {
    var vip: String
    var currentLevel: Int
    var index: Int
    var data: LevelInfoModel
    @EnvironmentObject var viewModel: MemberViewModel
    @EnvironmentObject var mainViewmodel: MainViewModel
    
    var body: some View {
        HStack(spacing: 1) {
            VipTableCell(title: vip)
        }
    }
}
