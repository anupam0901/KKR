//
//  Constants.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation
import SwiftUI

var keyTranslations: [String: String]?

let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
let appBuildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String

struct Constants {
    // static var domainName = "https://h5-web-dev.kkr88819.com" // Dev
    static let TGUrl = "/kkr-games-orchestration-center/game/tg"

    static var domainName: String {
         #if Dev
        return "https://web-dev.kkr88819.com"
        #elseif SIT
        return "https://web-test.kkr88819.com"
        #elseif UAT
        return "https://web-uat.kkr88819.com"
         #else
        return "https://prod-web.kkr88819.com"
        #endif
    }
    static var merchantCode: String {
         #if Dev
        return "M54452"
        #elseif SIT
        return "M34794"
        #elseif UAT
        return "M34794"
        #elseif Malaysia
        return "M31491" // KOK Malaysia
        #elseif Thai
        return "M18017" // KOK Thai
        #elseif KOK
        return "M77234" // KOK(Main KOK) Merchant
        #else
        return "M21353"
        #endif
    }
    // MARK: - Base URL for APis
    static var baseUrl: String {
        #if Dev
        return "https://gateway-game-dev.kkr88819.com"
        #elseif SIT
        return "https://gateway-game-test.kkr88819.com"
        #elseif UAT
        return "https://gateway-game-uat.kkr88819.com"
        #else
        return "https://k8newaaap.com"
        #endif
    }
    
    // MARK: - Socket Url
    static var redEnvelopSocketUrl: String {
        #if Dev
        return "wss://gateway-game-dev.kkr88819.com/game/ws/notice"
        #elseif SIT
        return "wss://gateway-game-test.kkr88819.com/game/ws/notice"
        #elseif UAT
        return "wss://gateway-game-uat.kkr88819.com/game/ws/notice"
        #else
        return "wss://k8newaaap.com/game/ws/notice"
        #endif
    }  
    
    static var roomSocketUrl: String {
        #if Dev
        return "wss://gateway-game-dev.kkr88819.com"
        #elseif SIT
        return "wss://gateway-game-test.kkr88819.com"
        #elseif UAT
        return "wss://gateway-game-uat.kkr88819.com"
        #else
        return "wss://k8newaaap.com"
        #endif
    }
    
    struct SOCKETURLROOM {
        static let endpoint = URL(string: Constants.roomSocketUrl + "/game/ws/kk/room")!
    }
    struct ProtoBufWSUrl {
        static let tgSocketHome = URL(string: Constants.roomSocketUrl + "/ws/game/tg-socket")!
    }

    static var baseImageUrl: String {
        return "http://images.kk88825.net"
    }
    
    static var name: String {
        #if Dev
        return "(\(appBuildNumber ?? "")) (Dev)"
        #elseif UAT
            return "(UAT)"
        #elseif SIT
            return "(\(appBuildNumber ?? "")) (SIT)"
        #else
            return ""
        #endif
    }
    
    static var pageSize: Int = 20
    static var subgameRowCount = 3
    // For Firebase
    static var googleService: String {
        #if Malaysia
            return "GoogleService-Info-Malaysia"
        #elseif Thai
            return "GoogleService-Info-Thai"
        #elseif KOK
            return "GoogleService-Info_KOK"
        #else
            return "GoogleService-Info"
        #endif
    }
}

extension UIScreen {
   static let screenWidth = UIScreen.main.bounds.size.width
   static let screenHeight = UIScreen.main.bounds.size.height
   static let screenSize = UIScreen.main.bounds.size
}
