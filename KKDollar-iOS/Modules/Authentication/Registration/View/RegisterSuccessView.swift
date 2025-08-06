//
//  RegisterSuccessView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 06/10/23.
//

import SwiftUI
import UniformTypeIdentifiers

struct RegisterSuccessView: View {
    @Binding var isVisible: Bool
    @Binding var phoneNumber: String
    @Binding var countryCode: String
    @Binding var userInfoModel: UserInfoDataModel?
    var registrationAction: ((Bool) -> Void)?
    
    var body: some View {
        if isVisible {
            ZStack {
                Image("register_bg")
                    .resizable()
                    .ignoresSafeArea()
                    .blur(radius: 0.5, opaque: true)
                    .scaledToFill()
                    .onTapGesture {
                        Utilize.hideKeyboard()
                    }
                VStack {
                    Image("aregister_success_icon")
                        .resizable()
                        .frame(width: 100, height: 108)
                    Text("congratulations_registration_successful".localizable)
                        .multilineTextAlignment(.center)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color.white)
                        .padding([.leading, .trailing], 20)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("\("your_account".localizable): \(userInfoModel?.account ?? "")")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.commonBg)
                            Spacer()
                            Button {
                                UIPasteboard.general.setValue(userInfoModel?.account ?? "",
                                                              forPasteboardType: UTType.plainText.identifier)
                                Toast.showPositiveMessage(message: "copy_successfully".localizable)
                            } label: {
                                Image("register_success_copy")
                                    .resizable()
                                    .frame(width: 20, height: 20)
                            }
                        }
                        .frame(height: 35)
                        .padding(10)
                        .background(Color.white.opacity(0.5))
                        HStack {
                            Text("\("your_phone_number".localizable): (\(countryCode)) \(getformatedPhoneNumber(phoneNumber: phoneNumber))")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color.commonBg)
                            Spacer()
                        }
                        .frame(height: 35)
                        .padding(10)
                        .background(Color.white.opacity(0.5))
                        CustomText("warm_reminder_registration".localizable, textColor: .white, font: .system(size: 12, weight: .bold))
                            .padding(.top, 8)
                        CustomButton(title: "go_to_game".localizable, backgroundImage: "login_btn", action: {
                            registrationAction?(true)
                        })
                        .padding(.top, 15)
                    }
                    .frame(width: UIScreen.main.bounds.width * 0.7)
                    .padding([.leading, .trailing], 20)
                    .padding([.top, .bottom], 10)
                    .background(Color.init(red: 1, green: 1, blue: 1).opacity(0.1))
                    .cornerRadius(8)
                }
                .padding([.leading, .trailing], 10)
            }
            .background(Color.red)
        }
    }
    
    func getformatedPhoneNumber(phoneNumber: String) -> String {
        if phoneNumber.count > 6 {
            var starString = ""
            for _ in 0 ..< phoneNumber.count - 3 {
                starString += "*"
            }
            let modifiedText = String(phoneNumber.prefix(2)) + "\(starString)" + String(phoneNumber.suffix(1))
            return modifiedText
        }
        return phoneNumber
    }
}

struct RegisterSuccessView_Previews: PreviewProvider {
    
    static var previews: some View {
        @State var isVisible = true
        @State var phoneNumber = ""
        @State var countryCode = ""
        @State var userInfoModel: UserInfoDataModel?

        RegisterSuccessView(isVisible: $isVisible,
                            phoneNumber: $phoneNumber,
                            countryCode: $countryCode,
                            userInfoModel: $userInfoModel)
    }
}
