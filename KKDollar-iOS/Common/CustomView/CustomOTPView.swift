//
//  CustomOTPView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 13/08/24.
//

import SwiftUI
import Combine

struct CustomOTPView: View {
    enum FocusPin: Hashable {
        case pin(Int)
    }

    @FocusState private var pinFocusState: FocusPin?
    @State private var pins: [String] = Array(repeating: "", count: 6) // Adjust the count as needed
    @Binding var enteredOTP: String
    var body: some View {
        VStack {
            HStack(spacing: 15) {
                ForEach(0..<pins.count, id: \.self) { index in
                    TextField("", text: $pins[index])
                        .modifier(OtpModifer(pin: $pins[index]))
                        .onChange(of: pins[index]) { newVal in
                            handlePinChange(for: index, newValue: newVal)
                        }
                        .focused($pinFocusState, equals: .pin(index))
                        .background(!pins[index].isEmpty ? .main : .otpBg)
                        .cornerRadius(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(!pins[index].isEmpty ? Color.clear : Color.otpBorder, lineWidth: 2)
                        )
                        .foregroundStyle(.white)
                        .font(.interExtraBold(size: 24))
                }
            }
        }
    }

    private func handlePinChange(for index: Int, newValue: String) {
        if newValue.count == 1 {
            if index < pins.count - 1 {
                pinFocusState = .pin(index + 1)
            }
            updateOTP()
        } else if newValue.isEmpty {
            if index > 0 {
                pinFocusState = .pin(index - 1)
            }
            updateOTP()
        }
    }
    
    private func updateOTP() {
           enteredOTP = pins.joined()
       }
    
}
struct OtpModifer: ViewModifier {

    @Binding var pin: String

    var textLimt = 1

    func limitText(_ upper: Int) {
        if pin.count > upper {
            self.pin = String(pin.prefix(upper))
        }
    }

    func body(content: Content) -> some View {
        content
            .multilineTextAlignment(.center)
            .keyboardType(.numberPad)
            .onReceive(Just(pin)) {_ in limitText(textLimt)}
            .frame(width: 53, height: 53)
    }
}
