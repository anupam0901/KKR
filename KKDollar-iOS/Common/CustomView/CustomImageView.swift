//
//  CustomImageView.swift
//  InfoWebiOS
//
//  Created by Bhadresh on 05/01/24.
//

import SwiftUI
import Kingfisher

struct CustomImageView: View {
    let imageUrl: String
    var placeHolder: ImageResource?
    let imageSize: CGSize
    var contentMode: SwiftUI.ContentMode = .fit
    var roundedCorner: RoundedCorner?
    var imageColor = Color.commonText
    var cornerRadius: CGFloat = 5
    var renderingMode: Image.TemplateRenderingMode = .original
    @State private var imageLoadingFailed = false
    
    var body: some View {
        if imageLoadingFailed {
            Image(placeHolder ?? .gamePlaceHolder)
                .resizable()
                .aspectRatio(imageSize.width / imageSize.height, contentMode: contentMode)
                .clipped()
                .cornerRadius(cornerRadius)
        } else {
            let url = URL(string: imageUrl)
            KFImage(url)
                .resizable()
                .onFailure { error in
                    // Handle failure here, you can log error or show a message
                    if let urlLength = url?.absoluteString.count, urlLength > 0 {
//                        print("Error loading image: \(error)")
                    }
                    // Set flag to indicate image loading failed
                    self.imageLoadingFailed = true
                }
                .placeholder {
                        ProgressView()
                            .scaleEffect(1.2)
                            .frame(height: imageSize.height)
                    }
                .renderingMode(renderingMode)
               // .indicator(.activity)
                .foregroundColor(imageColor)
                .aspectRatio(imageSize.width / imageSize.height, contentMode: contentMode)
                .clipped()
                .cornerRadius(cornerRadius)
        }
    }
}

struct CustomImageDynamicView: View {
    let imageUrl: String
    var placeHolder: ImageResource?
    var contentMode: SwiftUI.ContentMode = .fit
    var roundedCorner: RoundedCorner?
   
    var imageColor = Color.commonText
    var renderingMode: Image.TemplateRenderingMode = .original
    @State private var imageLoadingFailed = false
    @State var isTg = false
    let imageSize: CGFloat? = 0.0
    
    var body: some View {
        if imageLoadingFailed {
            // Show placeholder image if loading fails
            if isTg {
                Image(placeHolder ?? .gamePlaceHolder)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                
                //                    .clipped()
            } else {
                Image(placeHolder ?? .gamePlaceHolder)
                    .resizable()
                    .scaledToFit()
                    .clipped()
            }
        } else {
            if isTg {
                let url = URL(string: imageUrl)
                KFImage(url)
                    .resizable()
                    .onFailure { error in
                        // Handle failure here, you can log error or show a message
                        if let urlLength = url?.absoluteString.count, urlLength > 0 {
//                            print("Error loading image: \(error)")
                        }
                        // Set flag to indicate image loading failed
                        self.imageLoadingFailed = true
                    }
                    .placeholder {
                            ProgressView()
                                .scaleEffect(1.2)
                                .frame(height: 100)
                        }
                    .renderingMode(renderingMode)
                    .foregroundColor(imageColor)
                    .clipped()
            } else {
                let url = URL(string: imageUrl)
                KFImage(url)
                    .resizable()
                    .onFailure { error in
                        // Handle failure here, you can log error or show a message
                        if let urlLength = url?.absoluteString.count, urlLength > 0 {
//                            print("Error loading image: \(error)")
                        }
                        // Set flag to indicate image loading failed
                        self.imageLoadingFailed = true
                    }
                    .renderingMode(renderingMode)
                   // .indicator(.activity)
                     .scaledToFit()
                    .foregroundColor(imageColor)
                    .clipped()
            }
        }
    }
}

