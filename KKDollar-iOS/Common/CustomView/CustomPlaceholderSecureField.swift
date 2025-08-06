//
//  CustomPlaceholderSecureField.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 31/08/23.
//

import SwiftUI

struct CustomPlaceholderSecureField: View {
    @Binding var text: String
    var placeHolderString: String = ""
    
    var placeHolderColor: Color = .white.opacity(0.8)
    var textColor: Color = .white
    
    var inputAllowString: String = ""
    var maxCharacterLimit: Int = 0

    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeHolderString)
                    .foregroundColor(placeHolderColor)
            }
            
            SecureField("", text: $text)
                .foregroundColor(textColor)
                .modifier(OnlyNumberModifier(text: $text,
                                             inputAllowString: inputAllowString,
                                             maxCharacterLimit: maxCharacterLimit))
        }
    }
}
