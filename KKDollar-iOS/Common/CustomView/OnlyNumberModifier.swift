//
//  OnlyNumberModifier.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 24/10/23.
//

import SwiftUI
import Combine

// MARK: - Only allow to number while user have set keyboard as number in textfield
struct OnlyNumberModifier: ViewModifier {
    @Binding var text: String
    var inputAllowString: String = ""
    var maxCharacterLimit: Int = 0
    var onTextChange: ((String) -> Void)?
    
    func body(content: Content) -> some View {
        content
            .onReceive(Just(text)) { newValue in
                if inputAllowString.count > 0 {
                    if maxCharacterLimit > 0 {
                        if text.count <= maxCharacterLimit {
                            text = newValue.filter { inputAllowString.contains($0) }
                        } else {
                            debugPrint("Do not allow to add more....")
                            text = String(text.prefix(maxCharacterLimit))
                        }
                    } else {
                        text = newValue.filter { inputAllowString.contains($0) }
                    }
                }
                onTextChange?(newValue)
            }
    }
}
