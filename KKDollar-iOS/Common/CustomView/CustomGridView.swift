//
//  CustomGridView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/4/24.
//

import SwiftUI

struct CustomGridView<T: View>: View {
    var itemCount: Int
    var cellCount: Int
    @ViewBuilder var child: (Int) -> T
    
    var body: some View {
        VStack(alignment: .center, spacing: 15) {
            let rowCount = Int(ceil(CGFloat(itemCount)/CGFloat(cellCount)))
            ForEach(0..<rowCount, id: \.self) { i in
                HStack(spacing: 15) {
                    ForEach(0..<cellCount, id: \.self) { j in
                        let index = (cellCount*i) + j
                        if index < itemCount {
                            child(index)
                        }
                    }
                }
            }
        }.frame(width: UIScreen.screenWidth-32)
    }
}
