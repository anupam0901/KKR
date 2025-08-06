//
//  CustomTextField.swift
//  Animation
//
//  Created by lyborey on 14/3/24.
//

import UIKit
import SwiftUI
import Combine
struct CustomTextFieldAnimation<Content: View>: View {
    @Binding var text: String
    var placeHolder: String
    var fieldType: TextFieldType = .normal
    var isStarMark: Bool = false
    
    var leadingIcon: ImageResource?
    var trailingIcon: ImageResource?
    
    var errorMessageText: String = ""
    var isDisable: Bool = false
    var isBorderVisible: Bool = true
    
    var inputAllowString: InputAllow?
    var minCharacterLimit: Int = 0
    var maxCharacterLimit: Int = 0
    
    @Binding var isValidate: Bool
    var isLoginUsernameField: Bool?
    var keyboardType: UIKeyboardType = .default
    var isAutoCapitalize: UITextAutocapitalizationType = .sentences
    @State var isOtpSent: Bool = false
    @State var textField = MaterialTextFeild()
    @State var eyeToggle = false
    @State var isPresentCountry = false
    @State var isResponseSuccess = false
    @State var isFocus = false
    @State var update = false
    @State var isShowErrorMsg = false
    let content: Content
    var onTextChange: ((String) -> Void)?
    var onFocusLost: ((Bool) -> Void)?
    var onValid: (() -> Void)?
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                UITextFieldWrapper(
                    fieldtype: fieldType,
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
                    isFocus: $isFocus, isPhone: false, actionEndEditing: {
                        validate()
                    })
                .background(RoundedRectangle(cornerRadius: 10).fill(.textfieldBG))
                .onChange(of: text) { inputText in
//                    if fieldType != .otp {
                        onTextChange?(inputText)
//                        isShowErrorMsg = false
//                    }
                }
                .onReceive(Just(text)) { newString in
                    if maxCharacterLimit > 0 {
                        if newString.count > maxCharacterLimit {
                            text = String(newString.prefix(maxCharacterLimit))
                        }
                    }
                }
                .frame(height: 45)
                .disabled(isDisable)
                
            }
            .overlay(
                HStack {
                    Spacer()
                    if fieldType == .password {
                        Button {
                            eyeToggle.toggle()
                            if eyeToggle {
                                textField.isSecureTextEntry = false
                            } else {
                                textField.isSecureTextEntry = true
                            }
                        } label: {
                            Image(eyeToggle ? .eyeOpen : .eyeClose)
                                .padding(16)
                        }
                    } else {
                        content
                            .padding(.trailing, 4)
                    }
                }
            )
            .onTapGesture {
                self.textField.becomeFirstResponder()
            }
            if isShowErrorMsg {
                Text(errorMessageText)
                    .font(.system(size: 12))
                    .foregroundColor(.red)
                    .padding(.leading, 5)
            }
        }
        //            .onChange(of: isFocus) { _ in
        //                textField.isValidate = false
        //                if !isFocus {
        //                    if isValidate == false && text.count > 0 {
        //                        isShowErrorMsg = true
        //                        textField.isValidate = true
        //                    } else {
        //                        isShowErrorMsg = false
        //                    }
        //                } else {
        //                    isShowErrorMsg = false
        //                }
        //            }
        //            .onChange(of: isOtpSent) { _ in
        //                isOtpSent.toggle()
        //            }
        .onChange(of: isFocus) { _ in
            textField.isValidate = false
                validate()
         
        }
        .onChange(of: isValidate) {_ in
            if fieldType == .email  && !(isLoginUsernameField ?? false) {
                if isValidate {
                 
                    isShowErrorMsg = false
                    textField.isValidate = false
                } else {
                    isShowErrorMsg = true
                    textField.isValidate = true
                }
//                if isValidate == true {
//                        onValid?()  // Call API or other validation
//                            isShowErrorMsg = false
//                            textField.isValidate = false
//                } else if isValidate == false && text.count > 0 {
////                    if !isResponseSuccess {
//                        isShowErrorMsg = true
//                        textField.isValidate = true
////                    }
//                } else {
//                    isShowErrorMsg = false
//                    textField.isValidate = false
//                }
            }
        }
        .onAppear {
            textField.isValidate = false
        }
    }
    
    func validate() {
        if !isFocus {
            switch fieldType {
            case .otp:
                // Validate OTP field
                if isValidate == false && text.count > 0 && text.count < 6 {
                    isShowErrorMsg = true
                    textField.isValidate = true
                    onFocusLost?(true)
//                    AlertMessage.shared.showAlert(title: "Alert", message: errorMessageText)
                } else {
                    isShowErrorMsg = false
                }

            case .email:
                break
//                if fieldType == .email  && !(isLoginUsernameField ?? false) {
//                    if !isValidate {
//                        isShowErrorMsg = true
//                        textField.isValidate = true
//                    } else {
//                        isShowErrorMsg = false
//                        textField.isValidate = false
//                    }
//                }
                // Validate Email or Username field
//                if isValidate == true && !(isLoginUsernameField ?? false) {
//                        onValid?()  // Call API or other validation
//                            isShowErrorMsg = false
//                            textField.isValidate = false
//                } else if isValidate == false && text.count > 0 {
////                    if !isResponseSuccess {
//                        isShowErrorMsg = true
//                        textField.isValidate = true
////                    }
//                } else {
//                    isShowErrorMsg = false
//                    textField.isValidate = false
//                }
                
            case .password:
                // Validate Password or Confirm Password field
                if isValidate == false && text.count > 0 {
                    isShowErrorMsg = true
                    textField.isValidate = true
                } else {
                    isShowErrorMsg = false
                    textField.isValidate = false
                }

            default:
                // Handle other field types if necessary
                isShowErrorMsg = false
            }

            // Check if error message needs to be updated from API
//            if isValidate == false && fieldType == .email && !(isLoginUsernameField ?? false) && !isResponseSuccess {
////                onValid?() // Trigger API call for validation
//                isShowErrorMsg = true
//                textField.isValidate = true
//            }
        } else {
            // If field is focused, hide error message
            isShowErrorMsg = false
        }
    }
}

struct UITextFieldWrapper: UIViewRepresentable {
    var fieldtype: TextFieldType
    var keyboardType: UIKeyboardType
    var placerHolder: String
    var isStarMark: Bool
    var leadingIcon: ImageResource?
    var trailingIcon: ImageResource?
    var isAutoCapitalize: UITextAutocapitalizationType
    var minCharacterLimit: Int
    var maxCharacterLimit: Int
    var isDisable: Bool
    
    @Binding var text: String
    @Binding var textField: MaterialTextFeild
    @Binding var isFocus: Bool
    var isValidate: Bool = true
    var isPhone: Bool = true
    var actionEndEditing: (() -> Void)?
    var actionEndEditingPhone: (() -> Void)?
   
    func makeUIView(context: Context) -> UITextField {
        textField.delegate = context.coordinator
        textField.font = UIFont(name: "Inter-Regular", size: 14)
        textField.keyboardType = keyboardType
        textField.label.text = placerHolder
        textField.isStarMark = isStarMark
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        textField.setOutlineLineWidth(1, for: .editing)
        
        textField.setColorModel(ColorModel(textColor: UIColor(Color.primaryTextColor),
                                           floatingLabelColor: UIColor(Color.gray),
                                           normalLabelColor: UIColor(Color.placeHolderColor),
                                           outlineColor: .textFieldBorder), for: .normal)
        textField.setColorModel(ColorModel(textColor: UIColor(Color.primaryTextColor),
                                           floatingLabelColor: .activeTF,
                                           normalLabelColor: .activeTF,
                                           outlineColor: .activeTF), for: .editing)
        textField.setColorModel(ColorModel(textColor: UIColor(Color.primaryTextColor),
                                           floatingLabelColor: UIColor(Color.primaryThemeColor),
                                           normalLabelColor: .textFieldError,
                                           outlineColor: .textFieldError), for: .error)
        textField.setColorModel(ColorModel(with: .disabled), for: .disabled)
        
        textField.isUserInteractionEnabled = !isDisable
        textField.updateLeftPadding(withImage: 56)
        if leadingIcon != nil {
            let left = UIImageView(image: UIImage(resource: leadingIcon!))
            left.contentMode = .scaleAspectFit
            
            let padding: CGFloat = 10 // This is the padding amount
            
            let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 24 + padding, height: 24))
            
            left.frame = CGRect(x: padding, y: 0, width: 24, height: 24)
            
            containerView.addSubview(left)
            
            textField.leftView = containerView
            textField.leftViewMode = .always
            textField.leftView?.contentMode = .scaleAspectFit
            
        }
        
        if trailingIcon != nil {
            let image = UIImageView(image: UIImage(resource: trailingIcon!))
            textField.rightView = image
            textField.rightViewMode = .always
            textField.leftView?.contentMode = .scaleAspectFit
        }
        
        if fieldtype == .password {
            textField.isSecureTextEntry = true
            let image = UIView()
            textField.rightView = image
            textField.rightViewMode = .always
            textField.textContentType = .oneTimeCode
        }
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
        //        if !isFocus {
        //            uiView.isValidate = !isValidInput() && uiView.text?.count ?? 0 > 0
        //        } else {
        //            uiView.isValidate = !isValidInput()
        //        }
    }
    
    func isValidInput() -> Bool {
        var isValidInput: Bool = true
        let textLength = text.count
        if textLength > 0 {
            if minCharacterLimit > 0 && textLength < minCharacterLimit {
                isValidInput = false
            }
            if maxCharacterLimit > 0 && textLength > maxCharacterLimit {
                isValidInput = false
            }
        }
        return isValidInput
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(
            text: $text,
            isFocus: $isFocus,
            showValidate: isValidate,
            actionEndEditing: actionEndEditing,
            isPhone: isPhone,
            actionEndEditingPhone: actionEndEditingPhone
        )
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        @Binding var text: String
        @Binding var isFocus: Bool
        var showValidate: Bool
        var isPhone: Bool
        var actionEndEditing: (() -> Void)?
        var actionEndEditingPhone: (() -> Void)?
        init(text: Binding<String>, isFocus: Binding<Bool>, showValidate: Bool, actionEndEditing: (() -> Void)?, isPhone: Bool, actionEndEditingPhone: (() -> Void)?) {
            _text = text
            _isFocus = isFocus
            self.showValidate = showValidate
            self.actionEndEditing = actionEndEditing
            self.isPhone = isPhone
            self.actionEndEditingPhone = actionEndEditingPhone
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            text = textField.text ?? ""
            textField.isValidate = false
        }
        func textFieldShouldReturn(_ textField: UITextField) -> Bool {
            textField.resignFirstResponder()
            return true
        }
        func textFieldDidBeginEditing(_ textField: UITextField) {
            self.isFocus = true
        }
        
        func textFieldDidEndEditing(_ textField: UITextField) {
            self.isFocus =  false
            
            actionEndEditing?()
            if isPhone {
                actionEndEditingPhone?()
            }
        }
    }
}
