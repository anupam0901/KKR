//
//  CountryPickerSheet.swift
//  KKDollar-iOS
//
//  Created by lyborey on 20/5/24.
//

import SwiftUI

struct CountryPickerSheet: View {
    @Binding var countryCode: String
    @Binding var showActionSheet: Bool
    @Binding var isSend: Bool
    @Binding  var countries: [CountryCodeModel]
    var action: (() -> Void)?
    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 5)
                .fill(Color.divider)
                .frame(width: 40, height: 5)
                .padding(.top, 10)
            Text(mobileSelectCountry.localizable)
                .font(.robotoBold(size: 14))
                .foregroundColor(.commonText)
                .padding(.vertical, 20)
            Divider()
            ScrollView {
                if !countries.isEmpty {
                    ForEach(0..<countries.count, id: \.self) { index in
                        Button {
                            countryCode = "+\(countries[index].code ?? "855")"
                            if countries[index].isSend == 0 {
                                isSend = false
                            } else {
                                isSend = true
                            }
                            
                            showActionSheet = false
                            action?()
                        } label: {
                            VStack(spacing: 0) {
                                HStack {
    //                                Image(countries[index].countryIcon ?? "Cambodia")
    //                                    .resizable()
    //                                    .frame(width: 50, height: 30)
    //                                    .cornerRadius(5)
                                    Text(countries[index].country ?? "Cambodia")
                                        .foregroundColor(Color.commonText)
                                        .font(.robotoMedium(size: 14))
                                    Spacer()
                                    Text("+\(countries[index].code ?? "855")")
                                        .foregroundColor(Color.commonText)
                                        .font(.robotoMedium(size: 14))
                                }
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                Divider()
                            }
                        }
                    }
                } else {
                    DataView(isEmpty: true, content: {})
                        .padding(.top, UIScreen.screenHeight/5)
                }
                
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
//        .onAppear {
//            if let url = Bundle.main.url(forResource: "areaCodes", withExtension: "plist"),
//               let data = try? Data(contentsOf: url),
//               let loadedItems = try? PropertyListDecoder().decode([AreaCodeModel].self, from: data) {
//                countries = loadedItems
//            }
//        }
    }
}
