//
//  WithdrawTextField.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 19/9/23.
//

import Foundation
import SwiftUI

struct WithdrawTextField: View {
    
    @State var title = ""
    @Binding var text: String
    @State var placeholder = ""
    @State var placeholderFontSize: CGFloat = 10
    @State var titleColor = Color.black
    @State var rightIcon = false
    @State var disable = false

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.localizable)
                .foregroundColor(titleColor)
                .font(.system(size: 14))
            HStack {
                TextField("", text: $text)
                    .foregroundColor(Color.black)
                    .accentColor(Color.blue)
                    .padding(.all)
                    .font(.system(size: 14))
                    .frame(height: 40)
                    .disabled(disable)
                
                    .placeholder(when: text.isEmpty) {
                        Text(placeholder.localizable)
                            .font(.system(size: placeholderFontSize))
                            .foregroundColor(.gray)
                            .padding(.all)
                        
                    }
                
                if rightIcon {
                    Image("unfold")
                        .padding()
                }
            }
            .border(Color.blue)
            .background(Color.white)
        }
    }
}
