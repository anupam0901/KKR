//
//  AppDownloadView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 04/09/24.
//

import SwiftUI

struct AppDownloadView: View {
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }, label: { Image(systemName: "chevron.left")
                        .imageScale(.large)
                        .foregroundStyle(Color.white)
                        .frame(width: 24, height: 30)
                })
                Spacer()
            }
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.appBG)
                VStack(spacing: 16) {
                    Group {
                        if let iosQR = Configuration.iosQRLink, iosQR != "" {
                            generateQRCode(text: iosQR)
                                .resizable()
                                .scaledToFit()
                        } else {
                            Image(.placeHolder)
                                .resizable()
                                .scaledToFit()
                        }
                    }
                    .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                    
                    Image(.apple)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: (UIScreen.screenHeight/2) * 0.1)
                    
                    TextSwiftUI(title: "iOS", size: 14, color: .commonText, weight: .bold)
                }
                .padding(20)
            }
            .frame(maxHeight: .infinity)
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.appBG)
                VStack(spacing: 16) {
                    Group {
                        if let androidQR = Configuration.androindQRLink, androidQR != "" {
                            generateQRCode(text: androidQR)
                                .resizable()
                                .scaledToFit()
                        } else {
                            Image(.placeHolder)
                                .resizable()
                                .scaledToFit()
                        }
                    }
                    .frame(width: 180, height: (UIScreen.screenHeight/2) * 0.4)
                    Image(.android)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: (UIScreen.screenHeight/2) * 0.1)
                    
                    TextSwiftUI(title: "Android", size: 14, color: .commonText, weight: .bold)
                }
                .padding(20)
            }
            .frame(maxHeight: .infinity)
        }
        .padding([.bottom, .horizontal], 16)
        .background(
            Color.black.opacity(0.5)
                .ignoresSafeArea()
        )
        .background(
            Image(.appDownloadBG)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
        .navigationBarHidden(true)
    }
    
    func generateQRCode(text: String) -> Image {
        let ciContext = CIContext()
        
        guard let data = text.data(using: .ascii, allowLossyConversion: false) else {
            return Image(systemName: "exclamationmark.octagon")
        }
        
        let filter = CIFilter.qrCodeGenerator()
        filter.message = data
        
        if let ciImage = filter.outputImage {
            // Scale up the image to the desired size
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            let scaledCIImage = ciImage.transformed(by: transform)
            
            if let cgImage = ciContext.createCGImage(scaledCIImage, from: scaledCIImage.extent) {
                return Image(uiImage: UIImage(cgImage: cgImage))
            }
        }
        return Image(systemName: "exclamationmark.octagon")
    }
}

#Preview {
    AppDownloadView()
}
