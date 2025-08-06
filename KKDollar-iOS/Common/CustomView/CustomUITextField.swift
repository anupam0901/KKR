//
//  CustomTextField.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 01/09/23.
//

import UIKit
import SwiftUI

struct CustomUITextField: UIViewRepresentable {
    @Binding var text: String
    @Binding var isEditing: Bool
    
    var placeHolderText: String
    var isSecureTextEntry: Bool
    var keyboardType: UIKeyboardType = .default
    var maxCharacterLimit: Int = 0
    var placeholderColor: UIColor = .white
    var textColor: UIColor = UIColor(Color.commonText)
    var onChangeTextAction: ((String) -> Void)?

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.text = text
        textField.isSecureTextEntry = isSecureTextEntry
        textField.delegate = context.coordinator
        textField.placeholder = placeHolderText
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 50))
        textField.leftViewMode = .always
        textField.keyboardType = keyboardType
        textField.font = .systemFont(ofSize: 14)
        textField.textColor = textColor
        
        textField.attributedPlaceholder = NSAttributedString(
            string: placeHolderText,
            attributes: [
                NSAttributedString.Key.foregroundColor: placeholderColor,
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14)
            ]
        )
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
        uiView.isSecureTextEntry = isSecureTextEntry
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, isEditing: $isEditing, maxCharacterLimit: maxCharacterLimit, onChangeTextAction: onChangeTextAction)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        @Binding var isEditing: Bool
        var maxCharacterLimit: Int
        var onChangeTextAction: ((String) -> Void)?
        
        init(text: Binding<String>, isEditing: Binding<Bool>, maxCharacterLimit: Int, onChangeTextAction: ((String) -> Void)?) {
            _text = text
            _isEditing = isEditing
            self.onChangeTextAction = onChangeTextAction
            self.maxCharacterLimit = maxCharacterLimit
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            text = textField.text ?? ""
            onChangeTextAction?(text)
        }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            let currentText = textField.text ?? ""
            let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
            if maxCharacterLimit > 0 {
                return maxCharacterLimit >= newText.count
            } else {
                return true
            }
        }
        
        func textFieldDidBeginEditing(_ textField: UITextField) {
            isEditing = true
        }
        
        func textFieldDidEndEditing(_ textField: UITextField) {
            isEditing = false
        }
    }
}
