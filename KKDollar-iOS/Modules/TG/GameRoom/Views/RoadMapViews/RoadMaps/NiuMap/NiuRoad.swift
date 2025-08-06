//
//  NiuRoad.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 12/07/25.
//
import SwiftUI

extension NiuMapView {
    var niuRoadMap: some View {
        GeometryReader { geo in
            let mapWidth = (geo.size.width / 3 - 1.0)
            ZStack {
                VisualEffectBlur(blurStyle: .systemUltraThinMaterialLight)
                                   .cornerRadius(5)
                HStack(spacing: 0.5) {
                    roadmapColumn(title: "P1".localizable, mapData: mapObj.niuP1.bigMapArr, mapWidth: mapWidth, height: geo.size.height)
                    roadmapColumn(title: "P2".localizable, mapData: mapObj.niuP2.bigMapArr, mapWidth: mapWidth, height: geo.size.height)
                    roadmapColumn(title: "P3".localizable, mapData: mapObj.niuP3.bigMapArr, mapWidth: mapWidth, height: geo.size.height)
                }
            }
        }
        .background(Color.black)
        .cornerRadius(5)
        .padding(.horizontal, 2)
        .padding(.top, 5)
        .padding(.bottom, 10)
    }
}

extension NiuMapView {
    @ViewBuilder
    func roadmapColumn(title: String, mapData: [BigRoadMapDataKK], mapWidth: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            ZStack {
                // Main blue background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "133564"),
                        Color(hex: "234A7C")
                    ]),
                    startPoint: .bottom,
                    endPoint: .top
                )
                
                // Inner shadow overlay
                InnerShadowNiu()
                
                // Text content
                HStack {
                    Spacer()
                    CustomText(title, textColor: Color(hex: "2BB8FF"), font: .interSemiBold(size: 11))
                        .padding(.leading, 3)
                        .shadow(color: .black.opacity(0.6), radius: 1, x: 0, y: 1)
                    Spacer()
                }
            }
            .frame(height: 25)
            .frame(maxWidth: .infinity)
            .clipped()
            
            VStack {
                NiuRoadMap(mapArrayChange: mapData, sizeW: mapWidth - 1, sizeH: height - 25)
                    .padding(.leading, 1)
            }.background(.white)
        }
        .clipped()
    }
}
struct InnerShadowNiu: View {
    var body: some View {
        ZStack {
            // Top shadow
            Rectangle()
                .fill(Color(hex: "133361"))
                .blur(radius: 6)
                .offset(y: 3)
                .mask(
                    Rectangle()
                        .fill(Color.white)
                        .blur(radius: 6)
                        .offset(y: -3)
                )
                .opacity(0.5)
            
            // Bottom shadow
            Rectangle()
                .fill(Color(hex: "133361"))
                .blur(radius: 4)
                .offset(y: -2)
                .mask(
                    Rectangle()
                        .fill(Color.white)
                        .blur(radius: 4)
                        .offset(y: 2)
                )
                .opacity(0.3)
            
            // Left shadow
            Rectangle()
                .fill(Color(hex: "133361"))
                .blur(radius: 4)
                .offset(x: 3)
                .mask(
                    Rectangle()
                        .fill(Color.white)
                        .blur(radius: 4)
                        .offset(x: -3)
                )
                .opacity(0.3)
            
            // Right shadow
            Rectangle()
                .fill(Color.black)
                .blur(radius: 4)
                .offset(x: -3)
                .mask(
                    Rectangle()
                        .fill(Color.white)
                        .blur(radius: 4)
                        .offset(x: 3)
                )
                .opacity(0.3)
        }
    }
}
struct VisualEffectBlur: UIViewRepresentable {
    var blurStyle: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: blurStyle))
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: blurStyle)
    }
}
