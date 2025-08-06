//
//  CustomCircleProgressBar.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 17/4/25.
//

import SwiftUI

struct CustomCircleProgressBar: View {
    var progress: CGFloat
    var number: Int
    var isLiveMode: Bool
    var body: some View {
        Group {
            if number != 0 {
                ZStack {
                    Circle()
                        .stroke(
                            Color.black.opacity(0.45),
                            style: StrokeStyle(lineWidth: 1)
                        )
                    
                    // Progress Ring
                    Circle()
                        .trim(from: 1 - progress, to: 1)
                        .stroke(
                            AngularGradient(gradient: Gradient(colors: [Color.yellow, Color(hex: "FF370E")]),
                                            center: .center,
                                            startAngle: .degrees(0),
                                            endAngle: .degrees(360)),
                            style: StrokeStyle(lineWidth: isLiveMode ? 1.5 : 3, lineCap: .butt)
                        )
                        .rotationEffect(.degrees(-90)) // start from top
                    
                    CustomText("\(Utilize.timeFormatted(number))",
                               textColor: .white,
                               font: .interBold(size: isLiveMode ? 9 : 16))
                }
                .frame(width: isLiveMode ? 17 : 36, height: isLiveMode ? 17 : 36)
            } else {
                EmptyView()
            }
        }
    }
}

struct HorizontalProgressBar: View {
    var progress: CGFloat // value between 0 and 1
    var isLive: Bool
    
    var body: some View {
        Group {
            if progress > 0.0 {
                GeometryReader { geometry in
                    ZStack(alignment: .trailing) {
                        // Background bar
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.45))
                            .frame(height: isLive ? 4 : 6)
                        
                        // Progress fill
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [Color(hex: "FFE16E"), Color(hex: "FF370E")]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: geometry.size.width * progress, height: isLive ? 4 : 6)
                    }
                }
                .frame(height: isLive ? 4 : 6)
            } else {
                EmptyView()
            }
        }
    }
}
