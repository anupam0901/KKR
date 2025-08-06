//
//  NoDataView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/10/23.
//

import SwiftUI

struct DataView<Content: View>: View {
    var isEmpty: Bool
    var textColor: Color = .commonText
    @ViewBuilder var content: () -> Content
    var isHomeView: Bool = false
    var body: some View {
        if isEmpty {
            VStack {
                if !isHomeView {
                    Spacer()
                }
                Image(.noDataFoundImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 168, height: 168)
                CustomText(mobileNoDataFound.localizable, textColor: textColor, font: .interSemiBold(size: 18))
                Spacer()
            }
            .ignoresSafeArea(.keyboard)
        } else {
            content()
        }
    }
}
