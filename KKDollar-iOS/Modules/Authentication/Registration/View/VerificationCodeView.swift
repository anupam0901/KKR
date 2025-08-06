//
//  VerificationCodeView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 30/08/23.
//

import SwiftUI

struct VerificationCodeView: View {
    @Binding var text: String
    @Binding var buttonText: String
    @Binding var isButtonEnable: Bool
    var onTextChange: ((String) -> Void)?
    var action: () -> Void = {}
    
    var body: some View {
        HStack {
            
//            CustomTextFieldView(text: $text,
//                                placeHolderText: "验证码".localizable,
//                                isBorderVisible: false,
//                                inputAllowString: .number,
//                                keyboardType: .numberPad,
//                                maxCharacterLimit: 10, onTextChange: onTextChange)
//            .padding(.trailing, 4)
            
            Button(action: action) {
                ZStack {
                    Image("register_vertify_n")
                        .resizable()
                    Text(buttonText.count > 0 ? buttonText : "发送验证码".localizable)
                        .font(.system(size: 12))
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color.commonText)
                }
            }
            .frame(width: 85, height: 40)
            .onTapGesture {
                Utilize.hideKeyboard()
            }
        }
        .frame(height: 44)
    }
}
