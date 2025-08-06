//
//  APIManager.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import Foundation
import Alamofire
import UIKit
import SwiftUI

struct BackendError {
    var errorCode: Int?
    var errorDescription: String = "Something went wrong"
}

struct ErrorManager {
    var apiResponseCode: Int
    var message: String
}

class RestApi: NSObject {
    @AppStorage("isConnect") private static var internet = Reachability.isConnectedToNetwork()
    static func fetchData<T: Decodable>(urlRequest: URLRequestConvertible,
                                        success: @escaping (T) -> Void,
                                        failure: @escaping (_ backendError: BackendError) -> Void) {
        if Reachability.isConnectedToNetwork() {
            // Adding common header for all reuqest
            var modifyRequest = urlRequest.urlRequest!
            modifyRequest.setHeader()
//            modifyRequest.timeoutInterval = 120
            AF.request(modifyRequest).responseDecodable(of: T.self) { response in
                let apiCode = RestApi.getApiCodeFromDataResponse(data: response.data ?? Data())
                switch response.result {
                case .success(let data):
                    let stausCode = response.response?.statusCode ?? 0
                    if let newData = response.data {
                        #if Dev || SIT || UAT
                        Debuger.shared.debugerResult(urlRequest: modifyRequest, data: newData, error: false)
                        #endif
                        switch stausCode {
                        case 401:
                            print(">>>>>>>STATUS CODE \(stausCode)")
                            success(data)
                            UserDataManager.shared.logoutUser(isAutoLogout: true, message: apiCode.message) // need to check
                        default:
                            success(data)
                        }
                    }
                case .failure(let error):
                    if let urlError = error.underlyingError as? URLError {
                        switch urlError.code {
                        case .cannotFindHost: // connect to wifi but no internet
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                failure(BackendError.init(errorDescription: error.localizedDescription))
                                if Reachability.isConnectedToNetwork() == false {
                                    self.internet = false
                                }
                            }
                        case .timedOut, .cannotConnectToHost: // connect to slow wifi or internet
                            print("------------timeout")
//                            failure(BackendError.init(errorDescription: error.localizedDescription))
//                            AlertMessage.shared.timeOut()
                            
                            if let urlString = urlRequest.urlRequest?.url as? URL {
                                if urlString.path.contains("/gameLobby/getMerchantInfoByDomainName") ||
                                    urlString.path.contains("/platformConfig/setting") ||
                                    urlString.path.contains("/customer/messages/keyEn") ||
                                    urlString.path.contains("/customer/findLanguage") ||
                                    urlString.path.contains("/appVersion/version") {
                                    failure(BackendError.init(errorDescription: error.localizedDescription))
                                   // AlertMessage.shared.timeOut()
                                   
                                    // need to check
                                } else {
                                    print(">>>.>>>", urlString)
                                    failure(BackendError.init(errorDescription: error.localizedDescription))
                                    AlertMessage.shared.timeOut()
                                }
                            }
                        default:
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                            AlertMessage.shared.somethingWentWrong()
                        }
                    } else {
//                        #if Dev || SIT || UAT
                        print("❌❌❌❌")
                        print(response.debugDescription)
                        print("❌❌❌❌")
//                        #endif
                        
                        let stausCode = response.response?.statusCode ?? 0
                        switch stausCode {
                        case 401:
                            UserDataManager.shared.logoutUser(isAutoLogout: true, message: apiCode.message)
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                        case 500...505:
                            if let urlString = urlRequest.urlRequest?.url as? URL {
                                if urlString.path.contains("/gameLobby/getMerchantInfoByDomainName") ||
                                    urlString.path.contains("/platformConfig/setting") ||
                                    urlString.path.contains("/customer/messages/keyEn") ||
                                    urlString.path.contains("/customer/findLanguage") ||
                                    urlString.path.contains("/appVersion/version") {
                                    failure(BackendError.init(errorDescription: error.localizedDescription))
                                    // need to check // test with wrong url
                                } else {
                                    //  internal server error
                                    failure(BackendError.init(errorDescription: error.localizedDescription))
                                    AlertMessage.shared.serverError()
                                }
                            }
                        default:
                            debugPrint("stausCode: \(stausCode): Request failed XXXXXXX002 File name:\(#file) \n Line Number: \(#line) \n Error message:\(error.localizedDescription)")
                            if let data = response.data,
                                    let jsonString = String(data: data, encoding: .utf8) {
                                     print("🔍 Raw JSON Response:")
                                     print(jsonString)
                                     print("🔍 Decoding Error:")
                                     print(error)
                                 }
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                            AlertMessage.shared.showAlert(message: error.localizedDescription)
                        }
                    }
                }
            }
        } else {
            // When device don't connect at all
            failure(BackendError.init(errorDescription: "internet_issue".localizable))
            internet = false
        }
    }
    
    private static func showSystemMaintanceUI(data: Data) {

        do {
            guard let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: AnyObject] else { return }
            if let dictData = json["data"] as? [String: Any] {
                let startTime: String = dictData["startTime"] as? String ?? ""
                let endTime: String = dictData["endTime"] as? String ?? ""
                RestApi.showSystemMaintanceScreen(startDate: startTime, endDate: endTime)
            } else {
                return
            }
        } catch let error {
            debugPrint("Error at file: \(#file) \n Error: \(error)")
        }
    }
    
    // MARK: - get api response status code from data
    private static func getApiCodeFromDataResponse(data: Data) -> ErrorManager {
        do {
            guard let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: AnyObject] else {
//                if let arrayObject = try JSONSerialization.jsonObject(with: data, options: []) as? [AnyObject] {
//                }
                return ErrorManager(apiResponseCode: 200, message: "")
            }
            if let code = json["code"] as? Int {
                let message: String = json["message"] as? String ?? ""
                return ErrorManager(apiResponseCode: code == 0 ? 200 : code, message: message)
            } else {
                return ErrorManager(apiResponseCode: 200, message: "")
            }
        } catch let error {
            debugPrint("Error at file: \(#file) \n Error: \(error)")
        }
        return ErrorManager(apiResponseCode: 200, message: "")
    }
    
    // MARK: - Perform picture upload with multipart
    static func performMultiPartFile<T: Decodable>(params: [String: String],
                                                   imageDataArray: [ImageData]?,
                                                   urlRequest: URLRequestConvertible,
                                                   success: @escaping (T) -> Void,
                                                   failure: @escaping (_ backendError: BackendError) -> Void) {
        if Reachability.isConnectedToNetwork() {
            // Indicator.showIndictorView(indicatoreTitle: "")
            // Adding common header for all reuqest
            var modifyRequest = urlRequest.urlRequest! // request never nil so force casting here
            if let header = urlRequest.urlRequest?.headers, header.count > 0 {
                debugPrint("urlRequest headers:\(header)")
            }
            modifyRequest.setHeader()
//            modifyRequest.timeoutInterval = 120
            AF.upload(multipartFormData: { (multipartFormData) in
                for (key, value) in params {
                    multipartFormData.append(value.data(using: .utf8)!, withName: key)
                }
                if let imageArray = imageDataArray {
                    for imageData in imageArray {
                        let mimeType = imageData.name.lowercased().hasSuffix(".png") ? "image/png" : "image/jpeg"
                        print("mimeType: \(mimeType) size: \(imageData.imageData.getSizeInMB())")
                        multipartFormData.append(imageData.imageData,
                                                 withName: "file",
                                                 fileName: imageData.name,
                                                 mimeType: mimeType)
                    }
                }
            }, with: modifyRequest).responseDecodable(of: T.self) { response in
                let apiCode = RestApi.getApiCodeFromDataResponse(data: response.data ?? Data())
                switch response.result {
                case .success(let data):
                    let stausCode = response.response?.statusCode ?? 0
                    if let newData = response.data {
                        Debuger.shared.debugerResult(urlRequest: modifyRequest, data: newData, error: false)
                    }
                    
                    switch stausCode {
                    case 401:
                        UserDataManager.shared.logoutUser(isAutoLogout: true, message: apiCode.message)
                    default:
                        success(data)
                    }
                case .failure(let error):
                    if let urlError = error.underlyingError as? URLError {
                        switch urlError.code {
                        case .cannotFindHost: // connect to wifi but no internet
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                failure(BackendError.init(errorDescription: error.localizedDescription))
                                if Reachability.isConnectedToNetwork() == false {
                                    self.internet = false
                                }                            }
                        case .timedOut, .cannotConnectToHost: // connect to slow wifi or internet
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                            AlertMessage.shared.timeOut()
                        default:
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                            AlertMessage.shared.somethingWentWrong()
                        }
                    } else {
                        failure(BackendError.init(errorDescription: error.localizedDescription))
                        debugPrint("error.localizedDescription ", error.localizedDescription)
                        debugPrint("error---", error)
                        
                        #if Dev || SIT || UIT
                        print("❌❌❌❌")
                        print(response.debugDescription)
                        print("\n Error response.description: \(response.description)")
                        print("❌❌❌❌")
                        #endif
                        let stausCode = response.response?.statusCode ?? 0
                        
                        switch stausCode {
                        case 401:
                            UserDataManager.shared.logoutUser(isAutoLogout: true, message: apiCode.message)
                            
                        case 500...504:
                            failure(BackendError.init(errorDescription: error.localizedDescription)) // need to check // test with wrong url
                            AlertMessage.shared.serverError()
                        default:
                            // TODOs: - Manage message if need to show
                            debugPrint("server_error: File name:\(#file) Line Number: \(#line) \n message:\(error.localizedDescription)")
                            //                        AlertMessage.shared.showAlert(title: "server_error".localizable, message: error.localizedDescription)
                            failure(BackendError.init(errorDescription: error.localizedDescription))
                        }
                    }
                }
            }
        } else {
            // Do not show internet not available
            failure(BackendError.init(errorDescription: "internet_issue".localizable))
            internet = false
        }
    }
    
    // MARK: - Show System Maintance Screen
    private static func showSystemMaintanceScreen(startDate: String, endDate: String) {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
            
            if let rootViewController = window.rootViewController, let rootView = rootViewController.view {
                let customView = SystemMaintenceView()
                customView.setupDataForStartData(startDate: startDate, endDate: endDate)
                customView.translatesAutoresizingMaskIntoConstraints = false
                window.addSubview(customView)
                // Set constraints
                customView.topAnchor.constraint(equalTo: rootView.topAnchor).isActive = true
                customView.leadingAnchor.constraint(equalTo: rootView.leadingAnchor).isActive = true
                customView.trailingAnchor.constraint(equalTo: rootView.trailingAnchor).isActive = true
                customView.bottomAnchor.constraint(equalTo: rootView.bottomAnchor).isActive = true
            }
        }
    }
    
    static func downloadAndSaveToPhotos(from url: String) {
        Utilize.checkPhotoPermission(alertMessage: mobilePleaseAllowPhotoLibrarySaveImages) {
            if Reachability.isConnectedToNetwork() {
                // Download the image using Alamofire
                DispatchQueue.main.async {
                    CustomLoader.show(autoHide: true)
                    AF.download(url).responseData { response in
                        switch response.result {
                        case .success(let data):
                            CustomLoader.hide()
                            if let image = UIImage(data: data) {
                                // Save the image to the Photos Library
                                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                                Toast.showPositiveMessage(message: mobileDownloaded.localizable)
                            } else {
                                Toast.showNegativeMessage(message: mobileFailed.localizable)
                            }
                        case .failure:
                            CustomLoader.hide()
                            Toast.showNegativeMessage(message: mobileFailed.localizable)
                        }
                    }
                }
            } else {
                // When device don't connect at all
                internet = false
            }
        }
    }
}
