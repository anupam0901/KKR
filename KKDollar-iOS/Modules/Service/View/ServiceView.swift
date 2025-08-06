//
//  ServiewView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 9/8/23.
//

import SwiftUI
import UniformTypeIdentifiers

struct ServiceView: View {
    @EnvironmentObject var homeVM: HomeViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var isLoading: Bool = false
    
    var body: some View {
        ZStack {
            Color.commonBg.edgesIgnoringSafeArea(.all)
            Image(.newHomeBackground)
                .resizable()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                CustomText(mobileSupport.localizable, font: .interBold(size: 16))
                    .toolbarEvelation()
                VStack(alignment: .leading, spacing: Dimens.gaps) {
                    if isLoading {
                        GeometryReader { proxy in
                            VStack(alignment: .leading, spacing: Dimens.gaps) {
                                ShimmerView()
                                    .frame(height: 15)
                                ShimmerView()
                                    .frame(width: 200, height: 15)
                                    .padding(.bottom, Dimens.largePadding)
                                ForEach(0..<10) { _ in
                                    ShimmerView()
                                        .frame(height: 50)
                                }
                            }
                            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .leading)
                            .clipped()
                        }
                    } else {
                        if let services = homeVM.serviceList, !services.isEmpty {
                            ScrollView {
                                CustomText(mobileSupportDescription.localizable,
                                           textColor: .commonGray, font: .robotoBold(size: 16))
                                .padding(.bottom, Dimens.largePadding)
                                VStack(spacing: 0) {
                                    ForEach(0..<services.count, id: \.self) { i in
                                        VStack(spacing: 0) {
                                            HStack(spacing: 0) {
                                                CustomImageView(
                                                    imageUrl: services[i].logo ?? "",
                                                    placeHolder: .placeHolder,
                                                    imageSize: CGSize(width: 1, height: 1),
                                                    cornerRadius: 0)
                                                .frame(width: 32, height: 32)
                                                .padding(.trailing, 15)
                                                VStack(alignment: .leading) {
                                                    CustomText(services[i].serviceName ?? "", textColor: .commonGray, font: .interMedium(size: 14), lineLimit: 1)
                                                    if services[i].serviceAccount?.isEmpty == false {
                                                        CustomText(services[i].serviceAccount ?? "", font: .interSemiBold(size: 16), lineLimit: 1)
                                                    }
                                                }
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                if let link = services[i].serviceLink, link.isValidEmail() {
                                                    CustomButton(title: mobileCopy.localizable, icon: .copyIc, isOutline: true, width: 90, height: 34, bgColor: .btnBG) {
                                                        UIPasteboard.general
                                                            .setValue(link, forPasteboardType: UTType.plainText.identifier)
                                                        Toast.showPositiveMessage(message: mobileCopiedToClipboard.localizable)
                                                    }
                                                } else {
                                                    Image(.arrowRight)
                                                        .resizable()
                                                        .frame(width: 24, height: 24)
                                                }
                                            }
                                            .padding(.vertical, 12)
                                            
                                            if i < services.count-1 {
                                                Color.panelDivider
                                                    .frame(height: 1)
                                            }
                                        }
                                        .background(Color.cardBg)
                                        .onTapGesture {
                                            if let link = services[i].serviceLink, !link.isValidEmail() {
                                                if let link = services[i].serviceLink, let appURL = URL(string: link) {
                                                    if UIApplication.shared.canOpenURL(appURL) {
                                                        if #available(iOS 10.0, *) {
                                                            UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                                        } else {
                                                            UIApplication.shared.openURL(appURL)
                                                        }
                                                    } else {
                                                        Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                                    }
                                                } else {
                                                    Toast.showNegativeMessage(message: mobileInvalidWebLink.localizable)
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, Dimens.largePadding)
                                .background(Color.cardBg)
                                .cornerRadius(Dimens.largeCornerRadius)
                                .overlay {
                                    RoundedRectangle(cornerRadius: Dimens.largeCornerRadius)
                                        .stroke(Color.textFieldBorder, lineWidth: 0.5)
                                }
                            }
                            .refreshable {
                                homeVM.getServiceList {
                                    isLoading = false
                                    homeVM.isSupportFetch = true
                                }
                            }
                          
                        } else {
                            DataView(isEmpty: true, content: {})
                        }
                        Spacer()
                    }
                }
                .padding(16)
            }
        }
        .titleNav(title: "", isSubView: false)
        .onAppear {
            Configuration.isContactSupport = true
            if !homeVM.isSupportFetch {
                isLoading = true
                homeVM.getServiceList {
                    isLoading = false
                    homeVM.isSupportFetch = true
                }
            }
        }
    }
}

struct TransparentView: UIViewRepresentable {
    var bgColor: Color = .clear
    func updateUIView(_ uiView: UIView, context: Context) {}
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        DispatchQueue.main.async {
            view.superview?.superview?.backgroundColor = UIColor(bgColor)
        }
        view.isUserInteractionEnabled =  true
        return view
    }
}

struct TransparentBlurView: UIViewRepresentable {
    
    typealias UIViewType = UIVisualEffectView
    var alpha: CGFloat = 0.5

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        view.alpha = alpha
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        DispatchQueue.main.async {
            if let backdropLayer = uiView.layer.sublayers?.first {
                backdropLayer.filters?.removeAll(where: { filter in
                    String(describing: filter) != "gaussianBlur"
                })
            }
        }
    }
}
