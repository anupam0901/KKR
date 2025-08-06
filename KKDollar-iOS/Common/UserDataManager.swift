//
//  UserDataManager.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/08/23.
//

import Foundation
import Alamofire
import SwiftUI
import WebKit

class UserDataManager: ObservableObject {
    static let shared: UserDataManager = UserDataManager()
    var merchantCode: String = ""
    var domainName: String = ""
    var merchantId: Int = 0
    @Published var userLogInStatus: Bool = false
    @Published var presentLoginScreen: Bool = false
    @Published var presentRegisterScreen: Bool = false
    @Published var defaultWithdrawBank: UserBankCardModel?
    
    // MARK: - User Token
    func saveUserTokenData(loginData: LoginModel) {
        if let encodedData = try? JSONEncoder().encode(loginData) {
            UserDefaults.standard.set(encodedData, forKey: UserPreferenceKeys.keyUserLoginTokenData.rawValue)
        }
    }
    
    func getUserLoginTokenData() -> LoginModel? {
        if let data = UserDefaults.standard.data(forKey: UserPreferenceKeys.keyUserLoginTokenData.rawValue) {
            if let decodedItems = try? JSONDecoder().decode(LoginModel.self, from: data) {
                return decodedItems
            }
        }
        return nil
    }
    
    func getUserLoginToken() -> String {
        return getUserLoginTokenData()?.accessToken ?? ""
    } 
  
    // MARK: - User details
    func saveUserData(loginData: UserInfoDataModel) {
        if let encodedData = try? JSONEncoder().encode(loginData) {
            UserDefaults.standard.set(encodedData, forKey: UserPreferenceKeys.keyUserDetailsData.rawValue)
            userLogInStatus = true
        }
    }
    
    func getUserData() -> UserInfoDataModel? {
        if let data = UserDefaults.standard.data(forKey: UserPreferenceKeys.keyUserDetailsData.rawValue) {
            if let decodedItems = try? JSONDecoder().decode(UserInfoDataModel.self, from: data) {
                return decodedItems
            }
        }
        return nil
    }
    
    // MARK: - Logout user & remove all keys
    func logoutUser(isAutoLogout: Bool = false, message: String = "") {
        UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserLoginTokenData.rawValue)
        UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserDetailsData.rawValue)
        UserDefaults.standard.removeObject(forKey: UserPreferenceKeys.keyUserMoneyData.rawValue)
        userLogInStatus = false
        Configuration.isLogin = false
        UserPreference.shared.resetDataOnLogout()
        Task { @MainActor in
            TGDataRepository.shared.groupLogout()
        }
        if isAutoLogout {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: {

                UserDataManager.shared.presentLoginScreen = true
            })
            Configuration.isAutoLogout = true
            clearWebViewCache()
        }
        if !message.isEmpty {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: {
                Toast.showNegativeMessage(message: message)
            })
        }
    }
    
    func isUserLoggedIn() -> Bool {
        return getUserLoginTokenData() != nil
    }
    
    // MARK: - User details visible on UI
    func getUserName() -> String {
        return getUserData()?.account ?? "Guest"
    }
    
    func setUserMoney(userMoney: UserMoneyData) {
//        Datamanager.shared.userManiBalance =  Double(userMoney.money ?? "") ?? 0.00
        if let encodedData = try? JSONEncoder().encode(userMoney) {
            UserDefaults.standard.set(encodedData, forKey: UserPreferenceKeys.keyUserMoneyData.rawValue)
        }
    }
    
    func getUserMoney() -> UserMoneyData? {
        if let data = UserDefaults.standard.data(forKey: UserPreferenceKeys.keyUserMoneyData.rawValue) {
            if let decodedItems = try? JSONDecoder().decode(UserMoneyData.self, from: data) {
                return decodedItems
            }
        }
        return nil
    }
    
    // MARK: - Clear webview cache
    func clearWebViewCache() {
        let websiteDataStore = WKWebsiteDataStore.default()
        let dataTypes = Set([
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache,
            WKWebsiteDataTypeOfflineWebApplicationCache,
            WKWebsiteDataTypeLocalStorage,
            WKWebsiteDataTypeCookies,
            WKWebsiteDataTypeSessionStorage,
            WKWebsiteDataTypeIndexedDBDatabases,
            WKWebsiteDataTypeWebSQLDatabases
        ])
        websiteDataStore.removeData(ofTypes: dataTypes, modifiedSince: Date(timeIntervalSince1970: 0)) {
            print("Cache cleared")
        }
    }
    
    func saveLocalisationFile(jsonResponse: [String: String]) {
        // 1. Convert JSON response to Data
        guard let jsonData = try? JSONSerialization.data(withJSONObject: jsonResponse, options: .prettyPrinted) else {
            print("Failed to convert JSON response to Data.")
            return
        }
        
        // 2. Get the Documents directory path
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Failed to get Documents directory.")
            return
        }
        
        // 3. Create the file URL
        let fileURL = documentsURL.appendingPathComponent("localization.json")
        
        // 4. Write Data to file
        do {
            try jsonData.write(to: fileURL, options: .atomic)
            print("JSON saved to file: \(fileURL.path)")
        } catch {
            print("Failed to write JSON to file: \(error.localizedDescription)")
        }
    }
    
    func readLocalisationFile() -> [String: String]? {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("Failed to get Documents directory.")
            return nil
        }
        
        let fileURL = documentsURL.appendingPathComponent("localization.json")
        do {
            let data = try Data(contentsOf: fileURL)
            if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: String] {
                return json
            }
        } catch {
            print("Failed to read JSON from file: \(error.localizedDescription)")
           
        }
        return nil
    }
}
