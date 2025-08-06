//
//  ReminderView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 6/9/24.
//

import SwiftUI

struct ReminderView: View {
    let text: String
    var body: some View {
        HStack(alignment: .top) {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundColor(.commonWarning)
                .frame(width: 24, height: 24)
                .padding(.top, -3)
            Text("\(mobileReminder.localizable): ")
                .foregroundColor(.commonWarning)
                .font(.interBold(size: 14)) +
            Text(text)
                .foregroundColor(.commonText)
                .font(.interRegular(size: 14))
        }
        .padding(Dimens.mediumPadding)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color.commonWarningBg)
        .cornerRadius(Dimens.cornerRadius)
    }
}
