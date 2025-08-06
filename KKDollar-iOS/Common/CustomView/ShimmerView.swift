//
//  ShimmerVIew.swift
//  KKDollar-iOS
//
//  Created by lyborey on 23/8/24.
//

import SwiftUI

struct ShimmerView: View {
    private let gradient = Gradient(colors: [
        Color(hex: "B5B5B5").opacity(0.5),
        Color(hex: "B5B5B5").opacity(0.9),
        Color(hex: "B5B5B5").opacity(0.5)
    ])
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1/60, paused: false)) { timeline in
            let date = timeline.date.timeIntervalSinceReferenceDate
            let offset = date.truncatingRemainder(dividingBy: 2) / 2 // range: 0 -> 1
            
            LinearGradient(
                gradient: gradient,
                startPoint: .init(x: -1 + offset * 2, y: 0.5),
                endPoint: .init(x: offset * 2, y: 0.5)
            )
            .cornerRadius(Dimens.cornerRadius)
        }
    }
}
