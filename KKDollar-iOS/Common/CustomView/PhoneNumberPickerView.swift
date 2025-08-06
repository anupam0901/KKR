//
//  PhoneNumberPickerView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 12/08/23.
//

import SwiftUI

struct PhoneNumberPickerView: View {
    @Binding var countryCode: String
    @Binding var text: String
    @Binding var isShow: Bool
    
    var isPlaceHolderVisible: Bool = false
    var backgroundColor: Color = Color.white.opacity(0.5)
    var onTextChange: ((String) -> Void)?
    var body: some View {
        HStack {
            Image("login_phone")
                .resizable()
                .frame(width: 12, height: 18)
                .padding(.leading, 10)
            HStack {
                Spacer(minLength: 0)
                Text(countryCode)
                    .font(.system(size: 12))
                    .foregroundColor(Color.primaryTextColor)
                Image("rolling_recordunfold")
            }
            .frame(width: 55)
            .onTapGesture {
                withAnimation(.spring()) {
                    isShow.toggle()
                    Utilize.hideKeyboard()
                }
            }
            CustomTextFieldAnimation(text: $text,
//                                     successResponse: .constant(false),
                                     placeHolder: "phoneNumber".localizable,
                                     fieldType: .mobileNo,
                                     isStarMark: true,
//                                     leadingIcon: .loginPhone,
                                     errorMessageText: "Please enter Password",
                                     minCharacterLimit: 6,
                                     maxCharacterLimit: 15,
                                     isValidate: .constant(false),
                                     content: EmptyView(), onTextChange: onTextChange)
//            CustomTextFieldView(text: $text,
//                                placeHolderText: "phoneNumber".localizable,
//                                isBorderVisible: false,
//                                inputAllowString: .number,
//                                keyboardType: .phonePad,
//                                minCharacterLimit: 6,
//                                maxCharacterLimit: 15,
//                                textBackgroundColor: .clear,
//                                placeholderColor: UIColor.white.withAlphaComponent(0.5),
//                                onTextChange: onTextChange)
            .onTapGesture {
                withAnimation(.spring()) {
                    isShow = false
                    Utilize.hideKeyboard()
                }
            }
        }
        .background(backgroundColor)
//        .frame(height: 30)
        .cornerRadius(8)
    }
}

struct NumberCodeDropDown: View {
    @Binding var countryCode: String
    @Binding var showActionSheet: Bool
    @Binding  var countries: [CountryCodeModel]
    var body: some View {
        VStack(spacing: 0) {
            if showActionSheet {
                Rectangle()
                    .fill(Color.black.opacity(0.1))
                    .frame(height: 50)
                VStack(spacing: 0) {
                    ScrollView {
                        VStack {
                            ForEach(0..<countries.count, id: \.self) { index in
                                Button {
                                    countryCode = countries[index].code ?? "855"
                                    showActionSheet = false
                                } label: {
                                    HStack {
                                        Text(countries[index].country ?? "Cambodia")
                                            .foregroundColor(Color.black)
                                            .font(.robotoMedium(size: 14))
                                            .padding(.leading, 16)
                                        Spacer()
                                        Text("+\(countries[index].code ?? "+855")")
                                            .foregroundColor(Color.black)
                                            .font(.robotoMedium(size: 14))
                                            .padding(.trailing, 16)
                                    }
                                    .padding(.vertical, 7)
                                    .frame(maxWidth: .infinity)
                                }
                            }}
//                        .frame(height: 150)
                    }
                }
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(5)
                .alignmentGuide(VerticalAlignment.center) { $0[.top] }
            }
        }
        .frame(height: 150)
//        .onAppear {
//            if let url = Bundle.main.url(forResource: "areaCodes", withExtension: "plist"),
//               let data = try? Data(contentsOf: url),
//               let loadedItems = try? PropertyListDecoder().decode([AreaCodeModel].self, from: data) {
//                countries = loadedItems
//            }
//        }
    }
}
