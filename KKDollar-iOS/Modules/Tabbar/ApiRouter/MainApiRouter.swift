//
//  MainApiRouter.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 29/8/23.
//

import Foundation
import Alamofire
import Contacts
import UIKit

enum MainApiRouter: URLRequestConvertible {
    case getMerchantInfoByDomainName
    case getAppVersion
    case getImageServerPath
    case saveVisitsDevice
    case findPhoneLoginSwitch
    case checkVerificationSwitchNew
    case languages
    case translation
    case queryMerchantGameTable
    
    var path: String {
        switch self {
        case .getMerchantInfoByDomainName:
            return "/kkr-games-orchestration-center/gameLobby/getMerchantInfoByDomainName"
        case .getAppVersion:
            return "/kkr-games-orchestration-center/appVersion/version"
        case .getImageServerPath:
            return "/downloadStation/getFileServerUrl"
        case .saveVisitsDevice:
            return  "/kkr-games-orchestration-center/visitsDevice/save/\(UIDevice.current.identifierForVendor?.uuidString.description ?? "")"
        case .findPhoneLoginSwitch:
            return  "/platformConfig/findPhoneLoginSwitch"
        case .checkVerificationSwitchNew:
            return  "/platformConfig/checkVerificationSwitchNew"
        case .languages:
            return "/kkr-games-orchestration-center/customer/findLanguage"
        case .translation:
            return "/kkr-games-orchestration-center/customer/messages/keyEn"
            
        case .queryMerchantGameTable:
            return "/kkr-games-orchestration-center/game/tg/game/kk/queryMerchantGameTableInfoList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getMerchantInfoByDomainName:
            return .post
        case .getAppVersion:
            return .get
        case .getImageServerPath:
            return .get
        case .saveVisitsDevice:
            return .post
        case .findPhoneLoginSwitch:
            return .get
        case .checkVerificationSwitchNew:
            return .get
        case .languages:
            return .get
        case .translation:
            return .get
            
        case .queryMerchantGameTable:
            return .get
        }
    }
    
    var encoding: URLEncoding {
        switch self {
        default:
            return .default
        }
    }
    
    func asURLRequest() throws -> URLRequest {
        var request = URLRequest(url: URL(string: Constants.baseUrl + path)!)
        var parameters = Parameters()
        switch self {
        case .getMerchantInfoByDomainName:
//            parameters["domainName"] = Constants.domainName
            parameters["merchantCode"] = Constants.merchantCode
            request = try JSONEncoding.default.encode(request, with: parameters)
        case .getAppVersion:
            if let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
                parameters["version"] = appVersion
                parameters["mobileOs"] = "ios"
            }
        case .saveVisitsDevice:
            request.httpMethod = method.rawValue
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            // Add Contact in the parameters
            var contactArray = [Parameters]()
            let store = CNContactStore()
            store.requestAccess(for: .contacts) { (granted, error) in
                if let error = error {
                    debugPrint("failed to request access", error)
                    return
                }
                if granted {
                    let keys = [CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneNumbersKey]
                    let requestContact = CNContactFetchRequest(keysToFetch: keys as [CNKeyDescriptor])
                    do {
                        try store.enumerateContacts(with: requestContact, usingBlock: { (contact, _) in
                            
                            var contactParams = Parameters()
                            let name = contact.familyName + contact.givenName
                            let phoneNumber = contact.phoneNumbers.map { $0.value.stringValue }
                            for  phone  in phoneNumber {
                                contactParams["mobileNumber"] = name
                                contactParams["contactName"] = phone
                                contactArray.append(contactParams)
                            }
                        })
                    } catch let error {
                        debugPrint("Failed to enumerate contact", error)
                    }
                    
                    parameters["voList"] = contactArray
                    
                    guard let jsonData = try? JSONSerialization.data(withJSONObject: parameters, options: .prettyPrinted) else {
                        debugPrint("Something is wrong while converting dictionary to JSON data.")
                        return
                    }
                    // TODOs: - Pass data in proper way for POST method
                    request.httpBody = jsonData
                    
                } else {
                    debugPrint("access denied")
                }
            }
            
        default:
            break
        }
        request.httpMethod = method.rawValue
        
        if self != .saveVisitsDevice && self != .getMerchantInfoByDomainName {
            request = try encoding.encode(request, with: parameters)
        }
        return request
    }
}
