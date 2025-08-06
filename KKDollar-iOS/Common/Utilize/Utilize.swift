//
//  Utilize.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation
import Alamofire
import SystemConfiguration
import ObjectiveC
import UIKit
import SwiftUI
import Photos
enum DeviceType {
    case small, medium, large, unknown
}

class Utilize {
    static let prefixStartTime = " 00:00:00"
    static let prefixEndTime = " 23:59:59"

    static func timeFormatted(_ totalSeconds: Int) -> String {
        let time = String(format: "%d", totalSeconds)
        var timer = time
        if time.count == 1 {
            timer = "0" + time
        }
        return timer
    }
  static func getDeviceType() -> DeviceType {
        let screenHeight = UIScreen.main.bounds.height
        switch screenHeight {
        case ...667.0: // iPhone SE, iPhone 8, iPhone 12 Mini
            return .small
        case 668.0...812.0: // iPhone X, iPhone 11 Pro, iPhone 13
            return .medium
        case 813.0...932.0: // iPhone 12 Pro Max, iPhone 14 Pro Max
            return .large
        default:
            return .unknown
        }
    }
    static func getDateStringFormat(dateString: String, formate: String = "yyyy/MM/dd") -> String {
        var  outputDate: String = ""
        let dateFormatter = DateFormatter()
        let tempLocale = dateFormatter.locale // save locale temporarily
        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let date = dateFormatter.date(from: dateString) {
            dateFormatter.dateFormat = formate
            dateFormatter.locale = tempLocale // reset the locale
            outputDate = dateFormatter.string(from: date)
            return outputDate
        }
        return ""
    }
    
    static func getDateStringWithFormate (date: Date, format: String = "yyyy-MM-dd") -> String {
        var  outputDate: String = ""
        let dateFormatter = DateFormatter()
        let tempLocale = dateFormatter.locale // save locale temporarily
        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
        dateFormatter.dateFormat = format
        dateFormatter.locale = tempLocale // reset the locale
        outputDate = dateFormatter.string(from: date)
        return outputDate
    }
    static func getDateStringWithFormateUTC (date: Date, format: String = "yyyy-MM-dd") -> String {
        var  outputDate: String = ""
        let dateFormatter = DateFormatter()
        //   dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
        dateFormatter.dateFormat = format
        //   dateFormatter.locale = tempLocale // reset the locale
        dateFormatter.timeZone = TimeZone(identifier: "UTC")
        outputDate = dateFormatter.string(from: date)
        return outputDate
    }
    static func getStringToDate(dateString: String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX") // Ensures consistency
        dateFormatter.timeZone = TimeZone.current
        if let date = dateFormatter.date(from: dateString) {
            return date
        }
        return Date()
    }
    
    static func formatToCurrency(_ amount: Double, withFractionZero: Bool = true) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_US")
        formatter.currencySymbol = UserPreference.shared.getUserCurrencty()
        formatter.minimumFractionDigits = withFractionZero ? 2 : 0
        formatter.maximumFractionDigits = 2
        
        if let formattedAmount = formatter.string(from: NSNumber(value: amount)) {
            return formattedAmount
        }
        
        return "\(UserPreference.shared.getUserCurrencty())0.00"
    }
    
   static func generateQRCode(qrCodeString: String) -> Image {
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return Image(.placeHolder)}
        let data = qrCodeString.data(using: .utf8)
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("Q", forKey: "inputCorrectionLevel")
        
        if let ciImage = filter.outputImage {
            let transform = CGAffineTransform(scaleX: 10, y: 10) // Scale for HD
            let scaledCIImage = ciImage.transformed(by: transform)
            
            if let cgImage = CIContext().createCGImage(scaledCIImage, from: scaledCIImage.extent) {
                return Image(uiImage: UIImage(cgImage: cgImage))
            }
        }
        return Image(.placeHolder)
    }
    
    static func getCurrentTime() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        return dateFormatter.string(from: Date())
    }
    
    static func getCurrentTimezone() -> String {
        let timeZone = TimeZone.current
        let secondsFromGMT = timeZone.secondsFromGMT()
        
        let hours = secondsFromGMT / 3600
        let minutes = abs(secondsFromGMT % 3600) / 60  // Get the remainder minutes
        
        let sign = hours >= 0 ? "+" : "-"  // Handle negative offsets properly
        let utcOffset = String(format: "UTC%@%02d:%02d", sign, abs(hours), minutes)
        return utcOffset
    }
    
    static func getCustomerUrl(customerMark: Int, customerAccount: String) -> String {
        switch customerMark {
        case 1:
            return "mqq://im/chat?chat_type=wpa&uin=\(customerAccount)&version=1&src_type=web"
        case 2:
            return "skype://\(customerAccount)?chat"
        case 3:
            return "https://t.me/\(customerAccount)"
        case 4:
            return "https://wa.me/\(customerAccount)"
        default:
            return ""
            
        }
    }
    
    static func formatActivityTime(start: String, end: String) -> String {
        if end.isEmpty {
            return "\(start) (GMT+8)"
        } else {
            return "\(start) (GMT+8) \(mobileTo.localizable) \(end) (GMT+8)"
        }
    }
    
    // MARK: - Current device Token
    static func getDevideId() -> String {
        if let devideId =  UIDevice.current.identifierForVendor?.uuidString {
            return devideId
        } else {
            return ""
        }
    }   
    
    static func getDevideName() -> String {
         let devideName = UIDevice.current.name
            return devideName
    }  
    
    static func getDevideVersion() -> String {
     let deviceVersion =  UIDevice.current.systemVersion
            return deviceVersion
    }
    
    static func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    static func jpegImage(image: UIImage, maxSizeinMb: Double) -> Data? {
        var maxQuality: CGFloat = 1.0
        var minQuality: CGFloat = 0.0
        var bestData: Data? = image.jpegData(compressionQuality: 0.9)
        while bestData?.getSizeInMB() ?? 0 > maxSizeinMb {
            let thisQuality = (maxQuality + minQuality) / 2
            guard let data = image.jpegData(compressionQuality: thisQuality) else { return nil }
            let thisSize = data.getSizeInMB()
            if thisSize > maxSizeinMb {
                maxQuality = thisQuality
            } else {
                minQuality = thisQuality
                bestData = data
            }
        }
        return bestData
    }
    
    static func popToRootView(animated: Bool = false) {
        findNavigationController(viewController: UIApplication.shared.connectedScenes
            .flatMap { ($0 as? UIWindowScene)?.windows ?? [] }.first { $0.isKeyWindow }?.rootViewController)?
            .popToRootViewController(animated: animated)
    }
    
    static private func findNavigationController(viewController: UIViewController?) -> UINavigationController? {
        guard let viewController = viewController else {
            return nil
        }
        
        if let navigationController = viewController as? UITabBarController {
            return findNavigationController(viewController: navigationController.selectedViewController)
        }
        
        if let navigationController = viewController as? UINavigationController {
            return navigationController
        }
        
        for childViewController in viewController.children {
            return findNavigationController(viewController: childViewController)
        }
        
        return nil
    }
    
    static func checkPhotoPermission(alertMessage: String, completion: @escaping () -> Void) {
    
        PHPhotoLibrary.requestAuthorization { status in
            switch status {
            case .authorized, .limited:
                completion()
            case .denied, .restricted, .notDetermined:
                DispatchQueue.main.async {
                    AlertMessage.shared
                        .showAlertWithButton(
                            title: mobileAlert.localizable,
                            message: alertMessage.localizable,
                            yesTitle: mobileOk.localizable, noTitle: mobileCancel.localizable) { btn in
                                if btn == 1 {
                                    if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                                        UIApplication.shared.open(appSettings)
                                    }
                        }
                    }
                }
            @unknown default:
                break
            }
        }
    }
    
    static func checkCameraPermission(completion: @escaping () -> Void) {
            let status = AVCaptureDevice.authorizationStatus(for: .video)
            switch status {
            case .authorized:
                completion()
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    if granted {
                        DispatchQueue.main.async {
                            completion()
                        }
                    } else {
                        DispatchQueue.main.async {
                            AlertMessage.shared
                                .showAlertWithButton(
                                    title: mobileAlert.localizable,
                                    message: mobilePleaseAllowCameraTakingPhoto.localizable,
                                    yesTitle: mobileOk.localizable, noTitle: mobileCancel.localizable) { btn in
                                        if btn == 1 {
                                            if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                                                UIApplication.shared.open(appSettings)
                                            }
                                        }
                                    }
                        }
                    }
                }
            case .denied, .restricted:
                DispatchQueue.main.async {
                    AlertMessage.shared
                        .showAlertWithButton(
                            title: mobileAlert.localizable,
                            message: mobilePleaseAllowCameraTakingPhoto.localizable,
                            yesTitle: mobileOk.localizable, noTitle: mobileCancel.localizable) { btn in
                                if btn == 1 {
                                    if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                                        UIApplication.shared.open(appSettings)
                                    }
                                }
                    }
                }
            @unknown default:
                DispatchQueue.main.async {
                    AlertMessage.shared
                        .showAlertWithButton(
                            title: mobileAlert.localizable,
                            message: mobilePleaseAllowCameraTakingPhoto.localizable,
                            yesTitle: mobileOk.localizable, noTitle: mobileCancel.localizable) { btn in
                                if btn == 1 {
                                    if let appSettings = URL(string: UIApplication.openSettingsURLString) {
                                        UIApplication.shared.open(appSettings)
                                    }
                                }
                            }
                }
            }
        }
    
    static func formatWalletAmount(_ amount: Double, isTwoDigit: Bool) -> String {
        //   let balanceValue = 14098.6553455
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.groupingSeparator = ","
        
        if isTwoDigit {
            numberFormatter.minimumFractionDigits = 2
            numberFormatter.maximumFractionDigits = 2
            numberFormatter.decimalSeparator = "."
            
            if let formattedNumber = numberFormatter.string(from: NSNumber(value: amount )) {
                return formattedNumber
            }
            return amount.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", amount) : String(amount)
        } else {
            // Convert to Int64 to remove decimals
            let roundedBalance = Int64(amount.rounded(.down))
            
            // Format as integer with commas
            numberFormatter.minimumFractionDigits = 0
            numberFormatter.maximumFractionDigits = 0
            
            if let formattedNumber = numberFormatter.string(from: NSNumber(value: roundedBalance)) {
                // Remove commas to check digit length
                let numberStringWithoutCommas = formattedNumber.replacingOccurrences(of: ",", with: "")
                
                // If the digit count exceeds 9, truncate and add "..."
                if numberStringWithoutCommas.count > 9 {
                    let truncatedNumber = String(numberStringWithoutCommas.prefix(9)) + "..."
                    
                    // Reinsert commas correctly
                    let finalFormattedNumber = self.formatWithCommas(truncatedNumber)
                    return finalFormattedNumber
                }
                return formattedNumber
            }
        }
        return String(amount)
    }
    
    static func formatWithCommas(_ numberString: String) -> String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.groupingSeparator = ","
        
        // Convert back to number and format with commas
        if let number = Int(numberString.replacingOccurrences(of: "...", with: "")) {
            return numberFormatter.string(from: NSNumber(value: number))! + "..."
        }
        
        return numberString
    }
}

public class Reachability {
    class func isConnectedToNetwork() -> Bool {
        var zeroAddress = sockaddr_in(sin_len: 0, sin_family: 0, sin_port: 0, sin_addr: in_addr(s_addr: 0), sin_zero: (0, 0, 0, 0, 0, 0, 0, 0))
        zeroAddress.sin_len = UInt8(MemoryLayout.size(ofValue: zeroAddress))
        zeroAddress.sin_family = sa_family_t(AF_INET)

        let defaultRouteReachability = withUnsafePointer(to: &zeroAddress) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {zeroSockAddress in
                SCNetworkReachabilityCreateWithAddress(nil, zeroSockAddress)
            }
        }

        var flags: SCNetworkReachabilityFlags = SCNetworkReachabilityFlags(rawValue: 0)
        if SCNetworkReachabilityGetFlags(defaultRouteReachability!, &flags) == false {
            return false
        }

        let isReachable = (flags.rawValue & UInt32(kSCNetworkFlagsReachable)) != 0
        let needsConnection = (flags.rawValue & UInt32(kSCNetworkFlagsConnectionRequired)) != 0
        let hasInternet = (isReachable && !needsConnection)
        return hasInternet
    }
}

class AlertMessage {
     var isAlertPresented = false
    static let shared = AlertMessage()
    @AppStorage("isDarkMode") private var isDarkMode = false
    func showAlert(title: String = "", message: String) {
        guard !isAlertPresented else {
            return
        }
        let alert = UIAlertController(title: title.localizable, message: message.localizable, preferredStyle: .alert)
        alert.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
        let action = UIAlertAction(title: mobileOk.localizable, style: .cancel) { _ in
            self.isAlertPresented = false
        }
        alert.addAction(action)
        //        if let window = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
        //            window.rootViewController?.present(alert, animated: true, completion: nil)
        //        }
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
            window.rootViewController?.present(alert, animated: true) {
                self.isAlertPresented = true
            }
            
        }
        
    }
    
    func showAlertWithButton(title: String = "",
                             message: String,
                             yesTitle: String = mobileYes.localizable,
                             noTitle: String = mobileNo.localizable,
                             action: ((Int) -> Void)? = nil) {
        Utilize.hideKeyboard()
        guard !isAlertPresented else {
            return
        }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
        let buttonNo = UIAlertAction(title: noTitle, style: .destructive) { _ in
            action?(0)
            self.isAlertPresented = false
        }
        alert.addAction(buttonNo)
        
        let buttonYes = UIAlertAction(title: yesTitle, style: .default) { _ in
            action?(1)
            self.isAlertPresented = false
        }
        alert.addAction(buttonYes)
        
        if let topmostViewController = UIViewController.topMostViewController(),
            !topmostViewController.isBeingPresented, !topmostViewController.isBeingDismissed {
            topmostViewController.present(alert, animated: true) {
                self.isAlertPresented = true
            }
        }
    }
    
    func showAlertTopOnView(title: String = "", message: String, ok: String? = mobileOk.localizable,isTg: Bool = false, action: ((Int) -> Void)? = nil) {
        Utilize.hideKeyboard()
        guard !isAlertPresented else {
            return
        }
        let alert = UIAlertController(title: title.localizable, message: message.localizable, preferredStyle: .alert)
        alert.overrideUserInterfaceStyle = isTg ? .dark : (isDarkMode ? .dark : .light)
//        let action = UIAlertAction(title: ok, style: .default, handler: nil)
        let action = UIAlertAction(title: ok, style: .default) { _ in
            action?(0)
            self.isAlertPresented = false
        }
        alert.addAction(action)
        
        if let topmostViewController = UIViewController.topMostViewController(),
            !topmostViewController.isBeingPresented, !topmostViewController.isBeingDismissed {
            topmostViewController.present(alert, animated: true) {
                self.isAlertPresented = true
            }
        }
    }
    
    func serverError() {
        let lang = UserPreference.shared.getDisplayLanguage()
        DispatchQueue.main.async {
            if lang.isEmpty == false {
                if lang == "zh_CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
                    self.showAlert(title: "错误", message: "内部服务器错误")
                } else if lang == "km" || lang == "km-KH" {
                    self.showAlert(title: "កំហុស", message: "កំហុសម៉ាស៊ីនមេខាងក្នុង")
                } else {
                    self.showAlert(title: "Error", message: "Internal Server Error")
                }
            } else {
                self.showAlert(title: mobileError.localizable, message: mobileInternalServerError.localizable)
            }
        }
    }
    
    func timeOut() {
        DispatchQueue.main.async {
            if Configuration.isLanguageKey {
                let message = mobileTheRequestTimedOut.localizable + "\n" + mobilePleaseCheckYourInternetSettings.localizable + " " + mobileAndTryAgain.localizable
                self.showAlert(title: mobileAlert.localizable, message: message)
            } else {
                let lang = UserPreference.shared.getDisplayLanguage()
                if lang.isEmpty == false {
                    if lang == "zh-CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
                        let chMessage = "请求超时\n请检查您的互联网设置 然后再试一次"
                        self.showAlertTopOnView(title: "错误", message: chMessage, ok: "好的")
                    } else if lang == "km" || lang == "km-KH" {
                        let khMessage = "សំណើអស់ពេល\nសូមពិនិត្យមើលការកំណត់អ៊ីនធឺណិតរបស់អ្នក និងព្យាយាមម្តងទៀត"
                        self.showAlertTopOnView(title: "កំហុស", message: khMessage, ok: "យល់ព្រម")
                    } else {
                        let enMessage = "The request timed out\nPlease check your internet settings and try again"
                        self.showAlertTopOnView(title: "Error", message: enMessage, ok: "OK")
                    }
                } else {
                    let message = mobileTheRequestTimedOut.localizable + "\n" + mobilePleaseCheckYourInternetSettings.localizable + " " + mobileAndTryAgain.localizable
                    self.showAlertTopOnView(title: mobileAlert.localizable, message: message)
                }
            }
        }
    }
    
    func somethingWentWrong() {
        DispatchQueue.main.async {
            if Configuration.isLanguageKey {
                let message = mobileSomethingWentWrong.localizable + "\n" + mobilePleaseCheckYourInternetSettings.localizable + " " + mobileAndTryAgain.localizable
                self.showAlert(title: mobileAlert.localizable, message: message)
            } else {
                let lang = UserPreference.shared.getDisplayLanguage()
                if lang.isEmpty == false {
                    if lang == "zh-CN" || lang == "zh-Hans" || lang == "zh-Hant-IN" || lang == "zh" {
                        let chMessage = "出了些问题\n请检查您的互联网设置 然后再试一次"
                        self.showAlertTopOnView(title: "错误", message: chMessage, ok: "好的")
                    } else if lang == "km" || lang == "km-KH" {
                        let khMessage = "មាន​អ្វីមួយ​មិន​ប្រក្រតី\nសូមពិនិត្យមើលការកំណត់អ៊ីនធឺណិតរបស់អ្នក និងព្យាយាមម្តងទៀត"
                        self.showAlertTopOnView(title: "កំហុស", message: khMessage, ok: "យល់ព្រម")
                    } else {
                        let enMessage = "Something went wrong\nPlease check your internet settings and try again"
                        self.showAlertTopOnView(title: "Error", message: enMessage, ok: "OK")
                    }
                } else {
                    let message = mobileSomethingWentWrong.localizable + "\n" + mobilePleaseCheckYourInternetSettings.localizable + " " + mobileAndTryAgain.localizable
                    self.showAlertTopOnView(title: mobileAlert.localizable, message: message)
                }
            }
        }
    }
}

class Debuger {
    
    static let shared = Debuger()
    
    func debugerResult(urlRequest: URLRequestConvertible, data: Data, error: Bool) {
        
        let url = urlRequest.urlRequest?.url!
        let strurl = url!.absoluteString
        let allHeaders = urlRequest.urlRequest.flatMap { $0.allHTTPHeaderFields.map { $0.description } } ?? "None"
        let body =  urlRequest.urlRequest.flatMap { $0.httpBody.map { String(decoding: $0, as: UTF8.self) } } ?? "None"
        let result = """
              ⚡️⚡️⚡️⚡️ Headers: \(allHeaders)
              ⚡️⚡️⚡️⚡️ Request Body: \(body)
        """
        print(result)
        //  #if DEBUG
        do {
            guard let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: AnyObject] else {
                if let arrayObject = try JSONSerialization.jsonObject(with: data, options: []) as? [AnyObject] {
                    self.formatArrayAnyObject(json: arrayObject, url: strurl, error: error)
                }
                return
            }
            self.formatDictionay(json: json, url: strurl, error: error)
        } catch {}
        //  #endif
    }
    
    private func printerFormat(url: String, data: String, error: Bool) {
        let printer = """
        URL -->: \(url)
        Response Received -->: \(data)
        """
        
        if error {
            print("❌❌❌❌\n\(printer)\n❌❌❌❌")
        } else {
            print("✅✅✅✅\n\(printer)\n✅✅✅✅")
        }
    }
    
    private func formatArrayAnyObject(json: [AnyObject], url: String, error: Bool) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted) else { return }
        let data = "\(NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue) ?? NSString())"
        self.printerFormat(url: url, data: data, error: error)
    }
    
    private func formatDictionay(json: [String: AnyObject], url: String, error: Bool) {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted) else { return }
        let data = "\(NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue) ?? NSString())"
        self.printerFormat(url: url, data: data, error: error)
    }
}

// MARK: - User Preference Keys
enum UserPreferenceKeys: String {
    case keyUserLoginTokenData
    case keyUserDetailsData
    case keyUserMoneyData
    case setRememberUserInfo
    case setUserCredentials
    case keySaveLastTapWalletName
    case keyLastGameListAPiCallTime
}

// MARK: - UserPreference
class UserPreference {
    private var isDarkMode = "isDarkMode"
    static let shared = UserPreference()
    private let selectedLanguage = "languageKey"
    private let selectedLanguageName = "languageNameKey"
    private let selectedLanguageId = "languageId"
    private let alertNoticeIdKey = "alertNoticeIdKey"
    private let keySaveImageServerPath = "keySaveImageServerPath"
    private let keySaveLogoImagePath = "keySaveLogoImagePath"
    private let keyShowCarouselAds = "keyShowCarouselAds"
    private let keyMoneySymbol = "moneySymbol"
    private let keyMoneyCode = "keyMoneyCode"
    static let changedLanguage = Notification.Name("changedLanguage")
    private let languageSource = "mobileFullSource"
    private let selectedLanguageIcon = "languageIcon"
    private let languageObj = "languageObj"
    private let registerStatus = "registerStatus"
    private let authSettings = "authSettings"
    private let registerType = "registerType"
    private let setOnlyUserAccPassword = "setOnlyUserAccPassword"
    private let setOnlyUserMobPassword = "setOnlyUserMobPassword"
    private let setOnlyUsername = "setOnlyUsername"
    private let setOnlyPhoneNumber = "setOnlyPhoneNumber"
    private let setOnlyCountryCode = "setOnlyCountryCode"
    private let setIsRememberPasswordForAcc = "setIsRememberPasswordForAcc"
    private let setIsRememberPasswordForMobile = "setIsRememberPasswordForMobile"
    private let isEnvelopClickFinish = "isEnvelopClickFinish"
    private let viewMode = "viewMode"
    private let setOtpObj = "otpObj"
//     let setRememberUserInfo = "setRememberUserInfo"
    private var defaults: UserDefaults {
        UserDefaults.standard
    }
    func saveViewMode(_ mode: SwitchViewMode) {
        UserDefaults.standard.set(mode.rawValue, forKey: viewMode)
    }
    func loadViewMode() -> SwitchViewMode {
        if let savedValue = UserDefaults.standard.string(forKey: viewMode),
           let mode = SwitchViewMode(rawValue: savedValue) {
            return mode
        }
        return .dealerRoad
    }

    func getIsDarkMode() -> Bool {
        guard let isDarkMode = defaults.object(forKey: isDarkMode) as? Bool else {
            return false
        }
        return isDarkMode
    }
    func setRegisterType(type: AuthenticationType) {
        defaults.set(type.rawValue, forKey: registerType)
        defaults.synchronize()
    }

    func getRegisterType() -> AuthenticationType? {
        guard let rawValue = defaults.string(forKey: registerType) else {
            return nil
        }
        return AuthenticationType(rawValue: rawValue)
    } 
    
    func setOnlyUserAccPassword(pasword: String) {
        defaults.set(pasword, forKey: setOnlyUserAccPassword)
        defaults.synchronize()
    }

    func getOnlyUserAccPassword() -> String {
        guard let password = defaults.object(forKey: setOnlyUserAccPassword) as? String else {
            return ""
        }
        return password
    }    
    
    func setOnlyUserMobPassword(pasword: String) {
        defaults.set(pasword, forKey: setOnlyUserMobPassword)
        defaults.synchronize()
    }

    func getOnlyUserMobPassword() -> String {
        guard let password = defaults.object(forKey: setOnlyUserMobPassword) as? String else {
            return ""
        }
        return password
    } 
    
    func setIsRememberPasswordForAcc(isRemember: Bool) {
        defaults.set(isRemember, forKey: setIsRememberPasswordForAcc)
        defaults.synchronize()
    }

    func getIsRememberPasswordForAcc() -> Bool {
        guard let isRemember = defaults.object(forKey: setIsRememberPasswordForAcc) as? Bool else {
            return false
        }
        return isRemember
    }
    
    func setIsEnvelopClickFinish(ispClickFinish: Bool) {
        defaults.set(ispClickFinish, forKey: isEnvelopClickFinish)
        defaults.synchronize()
    }

    func getIsEnvelopClickFinish() -> Bool {
        guard let isEnvelopClickFinish = defaults.object(forKey: isEnvelopClickFinish) as? Bool else {
            return false
        }
        return isEnvelopClickFinish
    }
    
    func setIsRememberPasswordForMobile(isRemember: Bool) {
        defaults.set(isRemember, forKey: setIsRememberPasswordForMobile)
        defaults.synchronize()
    }

    func getIsRememberPasswordForMobile() -> Bool {
        guard let isRemember = defaults.object(forKey: setIsRememberPasswordForMobile) as? Bool else {
            return false
        }
        return isRemember
    }
    
      func setOnlyUsername(username: String) {
        defaults.set(username, forKey: setOnlyUsername)
        defaults.synchronize()
    }

    func getOnlyUsername() -> String {
        guard let username = defaults.object(forKey: setOnlyUsername) as? String else {
            return ""
        }
        return username
    }
    
    func setOnlyPhoneNumber(phone: String) {
        defaults.set(phone, forKey: setOnlyPhoneNumber)
        defaults.synchronize()
    }

    func getOnlyPhoneNumber() -> String {
        guard let phone = defaults.object(forKey: setOnlyPhoneNumber) as? String else {
            return ""
        }
        return phone
    }
    
    func setOnlyCountryCode(code: String) {
        defaults.set(code, forKey: setOnlyCountryCode)
        defaults.synchronize()
    }

    func getOnlyCountryCode() -> String {
        guard let code = defaults.object(forKey: setOnlyCountryCode) as? String else {
            return ""
        }
        return code
    }
    
    func setLanguage(code language: String, name: String, id: Int, icon: String) {
//        Session.shared.setLanguage(code: language, name: name, id: "\"(id)", iconUrl: icon)
        defaults.set(language, forKey: selectedLanguage)
        print(">>>><<<<<<<", language)
        defaults.set(name, forKey: selectedLanguageName)
        defaults.set(id, forKey: selectedLanguageId)
        defaults.set(icon, forKey: selectedLanguageIcon)
//        defaults.set([language], forKey: "AppleLanguages")
        defaults.synchronize()
    } 
    
    func setLanguageObj(obj: LanguageListModel) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(obj) {
            defaults.set(encoded, forKey: languageObj)
        }
    }

    func getLanguageObj() -> LanguageListModel? {
        guard let languageData = defaults.data(forKey: languageObj),
              let language = try? JSONDecoder().decode(LanguageListModel.self, from: languageData) else {
            return nil
        }
        return language
    } 
    
    func setOtpObj(obj: OtpObject, keys: TimerOtpKeys ) {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(obj) {
            defaults.set(encoded, forKey: keys.rawValue)
        }
    } 
    
    func removeOtpObj(keys: TimerOtpKeys ) {
        defaults.removeObject(forKey: keys.rawValue)
    }

    func getOtpObj(keys: TimerOtpKeys) -> OtpObject? {
        guard let otpData = defaults.data(forKey: keys.rawValue),
              let obj = try? JSONDecoder().decode(OtpObject.self, from: otpData) else {
            return nil
        }
        return obj
    }
    func getLanguangeCode() -> String {
        guard let languageCode = defaults.object(forKey: selectedLanguage) as? String else {
            return ""
        }
        return languageCode
    }
    
    func getLanguangeName() -> String {
        guard let languageName = defaults.object(forKey: selectedLanguageName) as? String else {
            return ""
        }
        return languageName
    }
     
    func getLanguageIcon() -> String {
        guard let icon = defaults.object(forKey: selectedLanguageIcon) as? String else {
            return ""
        }
        return icon
    }
    
    func getLanguangeId() -> Int {
        guard let id = defaults.object(forKey: selectedLanguageId) as? Int else {
            return 0
        }
        return id
    }
    func setLanguageSource(sourceData: String) {
        defaults.set(sourceData, forKey: languageSource)
    }
    
    func getLanguageSource() -> String {
        guard let languageSource = defaults.object(forKey: languageSource) as? String else {
            return self.getSystemLanguage()
        }
        return languageSource
    }
    func getDisplayLanguage() -> String {
        guard let languageCode = defaults.object(forKey: selectedLanguage) as? String else {
            return getSystemLanguage()
        }
        return languageCode
    }
    func getSystemLanguage() -> String {
        let preferredLanguage = Locale.preferredLanguages.first
        let components = Locale.components(fromIdentifier: preferredLanguage ?? "")
        print(">>>>>", components)
        return components[NSLocale.Key.languageCode.rawValue] ?? ""
    }
    func resetSystemLanguage() {
        defaults.removeObject(forKey: selectedLanguage)
        defaults.removeObject(forKey: selectedLanguageName)
        defaults.removeObject(forKey: selectedLanguageId)
        defaults.synchronize()
    }
    
    // MARK: to set regisster status in whole app
    func setRegisterStatus(status language: Bool) {
        defaults.set(language, forKey: registerStatus)
        defaults.synchronize()
    }
    
   // MARK: to get regisster status in whole app
    func getRegisterStatus() -> Bool {
        guard let status = defaults.object(forKey: registerStatus) as? Bool else {
            return false
        }
        return status
    }

    func resetDataOnLogout() {
//        Datamanager.shared.accessToken = ""
        defaults.removeObject(forKey: alertNoticeIdKey)
        defaults.synchronize()
    }
    
    // MARK: - Manage notice alert flag
    func isShowNoticeAlert(list: [AlertNoticeData]) -> Bool {
        let saveNoticeIds: [String] = UserDefaults.standard.object(forKey: alertNoticeIdKey) as? [String] ?? []
        var arrNoticeList: [String] = []
        
        if saveNoticeIds.count > 0 {
            for obj in list where saveNoticeIds.contains("\(obj.id)") == false {
                arrNoticeList.append("\(obj.id)")
            }
        } else {
            return list.count > 0 ? true : false
        }
        
        return arrNoticeList.count > 0 ? true : false
    }
    
    func saveConfirmNoticeAlertIds(list: [AlertNoticeData]) {
        // Save notice ID to display only one time
        var saveNoticeIds: [String] = UserDefaults.standard.object(forKey: alertNoticeIdKey) as? [String] ?? []
        for obj in list {
            saveNoticeIds.append("\(obj.id)")
            let arrIds = list.map { String($0.id)}
            saveNoticeIds.append(contentsOf: arrIds)
        }
        let unique = Array(Set(saveNoticeIds))
        UserDefaults.standard.set(unique, forKey: alertNoticeIdKey)
    }
    
    // MARK: - Set & Get images  path
    func setImageServerPath(path: String) {
        defaults.set(path, forKey: keySaveImageServerPath)
    }
    
    func getImageServerPath() -> String? {
        guard let serverPath = defaults.object(forKey: keySaveImageServerPath) as? String else {
            return nil
        }
        return serverPath
    }
    
    func setLogoImageUrl(path: String) {
        defaults.set(path, forKey: keySaveLogoImagePath)
    }
    
    func getLogoImageUrl() -> String? {
        guard let filePath = defaults.object(forKey: keySaveLogoImagePath) as? String else {
            return nil
        }
        return filePath
//        if let serverPath = getImageServerPath() {
//            return "\(serverPath)\(filePath)"
//        } else {
//            return nil
//        }
    }
    
    // MARK: - Money Symbol From Server
    func setMoneySymbolFromServer(symbol: String) {
        defaults.set(symbol, forKey: keyMoneySymbol)
    }
    private func getMoneySymbolFromServer() -> String {
        if let symbol = defaults.object(forKey: keyMoneySymbol) as? String, symbol.count > 0 {
            return symbol
        }
        return "$"
    }
    
    func getUserCurrencty() -> String {
        return getMoneySymbolFromServer()
    }  
    
    func setMoneyCodeFromServer(code: String) {
        defaults.set(code, forKey: keyMoneyCode)
    }
    
    private func getMoneyCodeFromServer() -> String {
        if let symbol = defaults.object(forKey: keyMoneyCode) as? String, symbol.count > 0 {
            return symbol
        }
        return "$"
    }
    
    func getUserCurrencyCode() -> String {
        return getMoneyCodeFromServer()
    }
    
    func setShowCarouselAds(isShow: Bool) {
        defaults.set(isShow, forKey: keyShowCarouselAds)
    }
    
    func getShowCarouselAds() -> Bool {
        guard let isShow = defaults.object(forKey: keyShowCarouselAds) as? Bool else {
            return true
        }
        return isShow
    }
    
    func getPageSizeForApi() -> Int {
        return 15
    }
    
    func saveLastWalletSelectedName(name: String?) {
        if let wName = name, wName.count > 0 {
            defaults.setValue("\(wName)", forKey: UserPreferenceKeys.keySaveLastTapWalletName.rawValue)
        } else {
            defaults.removeObject(forKey: UserPreferenceKeys.keySaveLastTapWalletName.rawValue)
        }
    }
    
    func getLastWalletSelectedName() -> String? {
        if let walletName = defaults.value(forKey: UserPreferenceKeys.keySaveLastTapWalletName.rawValue) as? String, walletName.count > 0 {
            return walletName
        }
        return nil
    }
}

class Configuration {
    static let userLanguageKey = "UserLanguageKey"
    static var kBundleKey = 0
    static var envelopeClickFinish = false
    static var isContactSupport = true
    static var isLogin = false
    static var isForgetPassword = false
    static var isRegister = false
    static var isShowRedEnvelopIc = false
    static var isAuthScreen = false
    static var isRedEnvelopActive = false
    static var isCountdownFinish = false
    static var isAutoLogout = false
    static var openDepostiView = false
    static var userBalance: Double = 0.0
    static var withdrawalMaxMoney: String = "0"
    static var withdrawalMinMoney: String = "0"
    static var otpExpireTime: Int = 0
    static var maxbankCardLimitMaster: Int = 0
    static var maxbankCardLimit: Int = 0
    static var remainingTime: Int = 5
    static var iosQRLink: String? = ""
    static var androindQRLink: String? = ""
    static var selectedLanguage: LanguageListModel?
    static var lang: String = ""
    static var registerOtpTime: Int = Configuration.otpExpireTime
    static var authSettings: RegistrationSettingsModel?
    static var isLanguageKey: Bool = false
    static var isEnvelopClickFinish: Bool = false
    static var isWmGame: Bool = false
    static var isRegisterOtpSent: Bool = false
    static var isLoginOtpSent: Bool = false
    static var isForgotPassOtpSent: Bool = false
    static var isGameRoom: Bool = false
    
    static var isTelegramRechargeActive: Bool = true
    
    static var isRechargeConfigOnlineActive: Bool = true
    static var isRechargeConfigOfflineActive: Bool = true
    static var isRechargeConfigVirtualCoinActive: Bool = true
    
    static var isDepositConfigBankcardActive: Bool = true
    static var isDepositConfigVirtualCoinActive: Bool = true
    
    static var activityId: Int = 0
    static var selectRechargeActivityRange: RechargeActivityRange?
    static var selectedHomeViewLastGameIndex: Int = 0
    static var dailyRechargeActivityAmountModel: DailyRechargeActivityAmountModel?
    
    class func setUserLanguage(userLanguage: String) {
        if !(userLanguage.count>0) {
            UserPreference.shared.resetSystemLanguage()
            return
        }
        let lang = Configuration.getSelectedLanguage(code: userLanguage)
//        UserPreference.shared.setLanguage(code: lang.code, name: lang.title, id: "\(lang.serverCode)")
        let value = Bundle.main.path(forResource: lang.code, ofType: "lproj")
        objc_setAssociatedObject(Bundle.main, &kBundleKey, value, .OBJC_ASSOCIATION_RETAIN)
        // NotificationCenter.default.post(name: Localization, object: nil)
        
    }
    
    class func userLanguage() -> String {
//        var userLanguage = UserPreference.shared.getLanguangeCode()
//        if userLanguage.isEmpty {
//            if let lang = Locale.preferredLanguages.first {
//                if lang.hasPrefix("zh-Hans") {
//                    userLanguage = "zh-Hans"
//                } else if lang.hasPrefix("en") {
//                    userLanguage = "en"
//                } else if lang.hasPrefix("km-KH") || lang.hasPrefix("km-US") {
//                    userLanguage = "km-KH"
//                } else if lang.hasPrefix("ms") {
//                    userLanguage = "ms"
//                } else if lang.hasPrefix("th") {
//                    userLanguage = "th"
//                } else {
//                    userLanguage = "zh-Hans"
//                }
//               // Configuration.setUserLanguage(userLanguage: languageList[i].code)
//                setUserLanguage(userLanguage: userLanguage)
//            }
//        }
        return ""
    }
    class func getLanguagesPlistArray() -> [LanguageModel] {
        
        var propertyListFormat =  PropertyListSerialization.PropertyListFormat.xml // Format of the Property List.
        var plistData: [[String: AnyObject]] = [[:]] // Our data
        let plistPath: String? = Bundle.main.path(forResource: "languages", ofType: "plist")! // the path of the data
        let plistXML = FileManager.default.contents(atPath: plistPath!)!
        do {// convert the data to a dictionary and handle errors.
            plistData = try PropertyListSerialization.propertyList(from: plistXML, options: .mutableContainersAndLeaves,
                                                                   format: &propertyListFormat) as? [[String: AnyObject]] ?? [[:]]
            
        } catch {
            print("Error reading plist: \(error), format: \(propertyListFormat)")
        }
        var langArray = [LanguageModel]()
        for dict in plistData {
            let imgCode: Int = dict["imgCode"] as? Int ?? 0
            let code: String = dict["code"] as? String ?? ""
            let iconName: String = dict["iconName"] as? String ?? ""
            let title: String = dict["title"] as? String ?? ""
            let serverCode: String = dict["serverCode"] as? String ?? ""
            let lang = LanguageModel(imgCode: imgCode, code: code, iconName: iconName, title: title, serverCode: serverCode)
            langArray.append(lang)
        }
        
        return langArray
    }
    
    class func getSelectedLanguage(code: String) -> LanguageModel {
        let languageArr = getLanguagesPlistArray()
        for lang in languageArr where lang.code == code && code.hasPrefix(code) {
            return lang
        }
        return LanguageModel(imgCode: 2, code: "en", iconName: "home_language_en", title: "English", serverCode: "en_US")
    }
}
extension UIViewController {
    class func topMostViewController() -> UIViewController? {
        
        // In iOS 13.0 and later,
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            let windows = windowScene.windows
            // Access windows specific to the scene
            if let keyWindow = windows.first(where: { $0.isKeyWindow }) {
                var topController = keyWindow.rootViewController
                while let presentedViewController = topController?.presentedViewController {
                    topController = presentedViewController
                }
                return topController
            }
        }
        /* under iOS 13 using without swiftlint waring
        if let keyWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
            var topController = keyWindow.rootViewController
            while let presentedViewController = topController?.presentedViewController {
                topController = presentedViewController
            }
            return topController
        }
        */
        return nil
    }
}

struct OtpObject: Codable {
    let number: String?
    let countryCode: String?
    let totalTime: String?
}

enum TimerOtpKeys: String {
    case login = "keyOtpTimerLogin"
    case register = "keyOtpTimerRegister"
    case forgotPass = "keyOtpTimerForgotPass"
}

extension Double {
    var afterDecimal2Digit: String {
        return String(format: "%.2f", self)
    }
    var afterDecimal2DigitNoZero: String {
            return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(self)
    }
    var formatedAmount: String {
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.groupingSeparator = ","
        numberFormatter.minimumFractionDigits = 2
        numberFormatter.maximumFractionDigits = 2
        numberFormatter.decimalSeparator = "."
        if let formattedNumber = numberFormatter.string(from: NSNumber(value: self )) {
            return formattedNumber
        }
        return truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", self) : String(self)
    }
}
