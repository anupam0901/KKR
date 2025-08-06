//
//  VoucherView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/9/24.
//

import SwiftUI

struct VoucherView: View {
    @Binding var image: UIImage
    @Binding var fileName: String
    @Binding var voucherLink: String
    let title: String
    let subTitle: String
    var onSelected: () -> Void
    
    @State private var showImagePicker: Bool = false
    @State private var showCamera: Bool = false
    @State private var choosePhotoUploadSource: Bool = false
    @State private var isImagePresented: Bool = false
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: Dimens.gaps) {
                ZStack(alignment: .topTrailing) {
                    Group {
                        if fileName != "" {
                            Image(uiImage: self.image)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(.galleryAdd)
                                .resizable()
                                .frame(width: 32, height: 32)
                        }
                    }
                    .frame(width: 60, height: 60)
                    .clipped()
                    .onTapGesture {
                        if fileName != "" {
                            showImagePicker = false
                            showCamera = false
                            isImagePresented = true
                        } else {
                            choosePhotoUploadSource = true
                        }
                    }
                    
                    if fileName != "" {
                        Button {
                            fileName = ""
                            voucherLink = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .frame(width: 24)
                                .frame(height: 24)
                                .foregroundColor(Color.red)
                        }
                        .padding([.top, .trailing], -8)
                    }
                }
                VStack(alignment: .leading) {
                    CustomText(title, textColor: .main, font: .interMedium(size: 14))
                    CustomText(subTitle, textColor: .commonGray, font: .interRegular(size: 12))
                }
                
                Spacer(minLength: 0)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: Dimens.cornerRadius)
                    .stroke(Color.main, style: StrokeStyle(lineWidth: 1, dash: [5]))
            )
            .background(Color.textfieldBG)
            .onTapGesture {
                if fileName == "" {
                    choosePhotoUploadSource = true
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(sourceType: .photoLibrary, selectedImage: self.$image, fileName: self.$fileName, onSelected: onSelected)
            } 
            .sheet(isPresented: $showCamera) {
                ImagePicker(sourceType: .camera, selectedImage: self.$image, fileName: self.$fileName, onSelected: onSelected)
            }
            .fullScreenCover(isPresented: $isImagePresented) {
                ImageViewer(image: Image(uiImage: self.image)) {
                    isImagePresented = false
                }
            }
            .actionSheet(isPresented: $choosePhotoUploadSource) {
                ActionSheet(title: Text(mobileChooseOption.localizable), message: nil, buttons: [
                    .default(Text(mobileCamera.localizable), action: {
                        Utilize.checkCameraPermission {
                            showCamera = true
                        }
                    }),
                    .default(Text(mobileGallery.localizable), action: {
                        Utilize.checkPhotoPermission(alertMessage: mobilePleaseAllowPhotoLibraryUploadImage) {
                            showImagePicker = true
                        }
                    }),
                    .cancel(Text(mobileCancel.localizable)) {}
                ])
            
        }
        }
    }
}
