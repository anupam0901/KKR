//
//  EventCard.swift
//  KKDollar-iOS
//
//  Created by lyborey on 10/8/23.
//

import SwiftUI

struct EventCard: View {
    var event: EventModel?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            CustomImageView(
                imageUrl: event?.appMainPic?.addingPercentEncoding() ?? "",
                placeHolder: .placeHolder,
                imageSize: CGSize(width: 1, height: 1),
                contentMode: .fill,
                cornerRadius: 10)
            VStack(alignment: .leading, spacing: 5) {
                CustomText(event?.mainTitle ?? "", font: .interBold(size: 14), lineLimit: 1)                
                CustomText(event?.name ?? "", font: .interRegular(size: 12), lineLimit: 1)
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(Color.cardBg) // common_bg2
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.22), radius: 5, x: 0, y: 4)
    }
}
