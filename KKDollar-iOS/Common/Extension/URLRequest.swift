//
//  URLRequest.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 25/08/23.
//

import Foundation
import Alamofire

extension URLRequest {
    mutating func setHeader(_ additionalHeaders: [String: String]? = nil) {
        if let token = UserDataManager.shared.getUserLoginTokenData()?.accessToken {
            self.headers.add(name: "Authorization", value: "Bearer \(token)")
        }
        if additionalHeaders != nil {
            additionalHeaders?.forEach { key, value in
                     self.setValue(value, forHTTPHeaderField: key)
            }
        }
        var langCode = ""
        if UserPreference.shared.getLanguageObj() == nil {
            langCode = UserPreference.shared.getLanguageSource()
            if langCode == "zh" {
                langCode = "zh-CN"
            } else {
                langCode = "en-US"
            }
            self.headers.add(name: "Accept-Language", value: langCode)
        } else {
            langCode = UserPreference.shared.getLanguageObj()?.languageCode ?? "en-US"
            self.headers.add(name: "Accept-Language", value: langCode)
        }
        self.timeoutInterval = 60
        self.headers.add(name: "Accept", value: "*/*")
        self.headers.add(name: "Content-Type", value: "application/json")
        self.headers.add(name: "X-Time-Zone", value: Utilize.getCurrentTimezone())
        self.headers.add(name: "merchantCode", value: Constants.merchantCode)
        self.headers.add(name: "currency", value: UserPreference.shared.getUserCurrencyCode())
//        print("self.headers ==>", self.headers)
//        self.headers.add(name: "merchantCode", value: "M36871")
    }
}

extension URL {
    
    func appending(_ queryItem: String, value: String?) -> URL {
        
        guard var urlComponents = URLComponents(string: absoluteString) else { return absoluteURL }
        
        // Create array of existing query items
        var queryItems: [URLQueryItem] = urlComponents.queryItems ??  []
        
        // Create query item
        let queryItem = URLQueryItem(name: queryItem, value: value)
        
        // Append the new query item in the existing query items array
        queryItems.append(queryItem)
        
        // Append updated query items array in the url component object
        urlComponents.queryItems = queryItems
        
        // Returns the url from new url components
        return urlComponents.url!
    }
}
