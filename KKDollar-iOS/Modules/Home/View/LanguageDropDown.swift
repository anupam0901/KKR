//
//  LnaguageDropDown.swift
//  KKDollar-iOS
//
//  Created by lyborey on 1/9/23.
//

import SwiftUI
import Kingfisher

struct LanguageDropDown: View {
    @Binding var showActionSheet: Bool
    @Binding var arrLang: [LanguageListModel]
    @StateObject var mainViewModel = MainViewModel()
    var body: some View {
        ZStack(alignment: .topTrailing) {
            if showActionSheet {
                Color.black.opacity(0.3).ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.spring()) {
                            showActionSheet = false
                        }
                    }
                VStack(spacing: 0) {
                    ForEach(0..<arrLang.count, id: \.self) { i in
                        VStack {
                            HStack {
                                Button {
                                    showActionSheet = false
                                    Configuration.lang = arrLang[i].languageCode ?? "en-US"
                                    Configuration.selectedLanguage = arrLang[i]
                                    UserPreference.shared.setLanguageObj(obj: arrLang[i])
                                } label: {
                                    VStack(alignment: .leading) {
                                        HStack {
                                            if let img = arrLang[i].languageIcon {
                                                KFImage(URL(string: "\(img)"))
                                                    .placeholder({
                                                        Image(.placeHolder).resizable()
                                                    })
                                                    .resizable()
                                                    .frame(width: 18, height: 18)
                                                    .cornerRadius(30)
                                            }
                                            
                                            Text(arrLang[i].languageName ?? "English")
                                                .font(.roboto(size: 14))
                                                .fontWeight( .regular)
                                                .frame(alignment: .leading)
                                                .foregroundColor(Color.commonText)
                                               
                                            Spacer()
                                        }
                                        .padding(.leading, 6)
                                    }
                                    .cornerRadius(5)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 38)
                                .background(Configuration.selectedLanguage?.languageCode == arrLang[i].languageCode ? .langSelectedDropdown : Color.clear)
                                .cornerRadius(5)
                            }
                            .frame(height: 38)
                        }
                    }
                }
                .padding(8)
                .frame(width: 120)
                .background(Color.inviteCodeCardBG)
                .cornerRadius(8)
                .transition(.scale(scale: 0, anchor: UnitPoint(x: 0.5, y: 0.1)))
                .padding(.top, 45)
                .padding(.trailing, 10)
            }
        }
    }
}
