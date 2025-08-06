//
//  ImageMapView.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 03/07/25.
//
import SwiftUI
import Kingfisher
struct CustomImageMapView: View {
    let imageUrl: String
    var placeHolder: String = "gamePlaceHolder"
    var contentMode: SwiftUI.ContentMode = .fit
    var roundedCorner: CGFloat? = nil
    var imageColor: Color = .commonText
    var renderingMode: Image.TemplateRenderingMode = .original
    var isLive: Bool = false
    var imageSize: CGSize? = CGSize(width: 100.0, height: 100.0)
    @State private var imageLoadingFailed = false
    private var url: URL? {
        URL(string: imageUrl)
    }
    
    var body: some View {
        Group {
            if imageLoadingFailed || url == nil {
                fallbackPlaceholder
            } else {
                if isLive {
                    KFImage(url)
                        .resizable()
                        .renderingMode(renderingMode)
                        .onFailure { error in
                            imageLoadingFailed = true
                        }
                        .cancelOnDisappear(true)
                        .aspectRatio(contentMode: contentMode)
                        .foregroundColor(imageColor)
                        .transaction { $0.animation = nil } // Disable transition flicker
                        .clipped()
                } else {
                    KFImage(url)
                        .resizable()
                        .renderingMode(renderingMode)
                        .onFailure { error in
                            imageLoadingFailed = true
                        }
                        .cancelOnDisappear(true)
                        .aspectRatio(imageSize!.width / imageSize!.height, contentMode: contentMode)
                        .foregroundColor(imageColor)
                        .ifLet(roundedCorner) { view, radius in
                            view.cornerRadius(radius)
                        }
                        .transaction { $0.animation = nil } // Disable transition flicker
                        .clipped()
                }
            }
        }
    }
    
    private var fallbackPlaceholder: some View {
        let image = Image(placeHolder)
            .resizable()
            .renderingMode(renderingMode)
            .foregroundColor(imageColor)
        
        return Group {
            image
                .scaledToFill()
                .frame(height: imageSize?.height)
                .frame(maxWidth: .infinity)
                .transaction { $0.animation = nil }
        }
    }
}
extension View {
    @ViewBuilder func ifLet<T, Content: View>(
        _ value: T?,
        transform: (Self, T) -> Content
    ) -> some View {
        if let value = value {
            transform(self, value)
        } else {
            self
        }
    }
}

