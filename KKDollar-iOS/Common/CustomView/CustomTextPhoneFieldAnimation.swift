//
//  CustomTextPhoneFieldAnimation.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/05/24.
//

import UIKit
import SwiftUI
import Combine

struct CustomTextPhoneFieldAnimation<Content: View>: View {
    
    @Binding var text: String
    @Binding var countryText: String
    
    var placeHolder: String
    var isStarMark: Bool = false
    
    var leadingIcon: ImageResource?
    var trailingIcon: ImageResource?
    
    var errorMessageText: String = ""
    var isDisable: Bool = false
    var isBorderVisible: Bool = true
    
    var inputAllowString: InputAllow?
    var minCharacterLimit: Int = 0
    var maxCharacterLimit: Int = 0
    
    var isValidate: Bool?
    var keyboardType: UIKeyboardType = .default
    var isAutoCapitalize: UITextAutocapitalizationType = .sentences
    let content: Content
    var onTextChange: ((String) -> Void)?
    var onTapCountry: (() -> Void)?
    
    @State private var textField = MaterialTextFeild()
    @State private var eyeToggle = false
    @State private var isPresentCountry = false
    @State private var isFocus = false
    @State private var update = false
    @State private var isShowErrorMsg = false
    var onValid: (() -> Void)?
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                UITextFieldWrapper(
                    fieldtype: .mobileNo,
                    keyboardType: keyboardType,
                    placerHolder: placeHolder,
                    isStarMark: isStarMark,
                    leadingIcon: leadingIcon,
                    trailingIcon: trailingIcon,
                    isAutoCapitalize: isAutoCapitalize,
                    minCharacterLimit: minCharacterLimit,
                    maxCharacterLimit: maxCharacterLimit,
                    isDisable: isDisable,
                    text: $text,
                    textField: $textField,
                    isFocus: $isFocus, isPhone: true,
                    actionEndEditingPhone: {
                        validatePhone()
                    })
                .background(RoundedRectangle(cornerRadius: 10).fill(.textfieldBG))
                .onChange(of: text) { inputText in
                    onTextChange?(inputText)
                    isShowErrorMsg = false
                }
                .onReceive(Just(text)) { newString in
                    if maxCharacterLimit > 0 {
                        if newString.count > maxCharacterLimit {
                            text = String(newString.prefix(maxCharacterLimit))
                        }
                    }
                }
                .frame(height: 45)
            }
            
            // Picker
            .overlay {
                if leadingIcon == nil {
                    HStack {
                        Button {
                            onTapCountry?()
                        } label: {
                            Text(countryText)
                                .font(.system(size: 14))
                                .foregroundColor(.commonText)
                                .padding(.leading, leadingIcon == nil ? 8 : 20)
                            
                            Image(.arrowDown)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 10, height: 10)
                                .padding(.trailing, 16)
                            
                            Divider()
                                .frame(height: 20)
                                .background(.commonGray)
                        }
                        .padding()
                        .background(Color.clear)
                        .disabled(isDisable)
                        Spacer()
                    }
                }
            }
            .overlay {
                HStack {
                    Spacer()
                    content
                }
                .padding(.trailing, 16)
            }
            .onTapGesture {
                self.textField.becomeFirstResponder()
            }
            if isShowErrorMsg {
                Text(errorMessageText)
                    .font(.system(size: 12))
                    .foregroundColor(Color.textFieldError)
            }
        }
        .onChange(of: isFocus) { _ in
            textField.isValidate = false
            if !isFocus {
                if isValidate == false && text.count > 0 {
                    isShowErrorMsg = true
                    textField.isValidate = true
                } else {
                    isShowErrorMsg = false
                }
            } else {
                isShowErrorMsg = false
            }
        }
        .onAppear {
            textField.isValidate = false
            if leadingIcon == nil {
                textField.updateLeftPadding(withImage: 90)
            }
        }
    }
    func validatePhone() {
        if !isFocus {
            if isValidate == false && text.count > 0 {
                isShowErrorMsg = true
                textField.isValidate = true
            } else if isValidate == true {
                isShowErrorMsg = true
                textField.isValidate = true
            } else {
                isShowErrorMsg = false
            }
        } else {
            isShowErrorMsg = false
        }
    }
}
