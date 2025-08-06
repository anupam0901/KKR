//
//  GameRoomMainRepresentable.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 26/3/25.
//

import SwiftUI

//struct GameRoomMainRepresentable: UIViewControllerRepresentable {
//    
//    var roomList: [CasinoTableData]?
//    var room: CasinoTableData?
//    var selectedIndex: Int?
//    var tabIndex: Int?
//    var integration: Int
//    var secondCurrency: String
//    var currentTableTimer: Int
//    typealias UIViewControllerType = GameRoomMainVC
//    
//    func makeUIViewController(context: Context) -> GameRoomMainVC {
//        let bundle = Bundle(for: GameRoomMainVC.self)
//        let storyboard = UIStoryboard(name: "Main", bundle: bundle)
//        guard let vc = storyboard.instantiateViewController(withIdentifier: "GameRoomMainVC") as? GameRoomMainVC else {
//            fatalError("Error: GameRoomMainVC not found in storyboard.")
//        }
//        ConfigurationBaccarat.shared.BaseUrlFromKK = Constants.baseUrl
//        ConfigurationBaccarat.shared.roomSocketUrlFromKK = Constants.roomSocketUrl
//        ConfigurationBaccarat.shared.keyTranslationsFromKK = keyTranslations
//        let userMoney = Double(UserDataManager.shared.getUserMoney()?.money ?? "0.0")
//        var username = ""
//        if let accountName = UserDataManager.shared.getUserData()?.name {
//            username = accountName
//        } else if let accountName = UserDataManager.shared.getUserData()?.account {
//            username = accountName
//        }
//        ConfigurationBaccarat.shared.balanceApiCalled = false
//        let washCodeMoney = Double(UserDataManager.shared.getUserMoney()?.washCode ?? "0.0")
//        let userChips = (UserDataManager.shared.getUserData()?.chips) ?? "1,2,5,10,20,50,100,200,500,1000,2000,5000,10000"
//        vc.baccaratInfo = BaccaratInfo(userMoney: userMoney,
//                                           userID: UserDataManager.shared.getUserData()?.userID,
//                                           username: username,
//                                           washCodeMoney: washCodeMoney,
//                                           userCurrency: UserPreference.shared.getUserCurrencty(),
//                                           chips: userChips,
//                                           merchantCode: Constants.merchantCode,
//                                           integration: self.integration,
//                                           secondCurrency: self.secondCurrency,
//                                       selectedTapIndex: self.selectedIndex ?? 0
//        )
//        vc.casinoData = self.room
//        vc.roomList = self.roomList
//        vc.selectedIndex = self.selectedIndex ?? 0
//        vc.tabIndex = self.tabIndex ?? 0
//        vc.currentTableTimer = currentTableTimer
//        return vc
//    }
//    
//    func updateUIViewController(_ uiViewController: GameRoomMainVC, context: Context) {
//    }
//    
//    func makeCoordinator() -> Coordinator {
//        Coordinator(self)
//    }
//    
//    class Coordinator: NSObject {
//        var parent: GameRoomMainRepresentable
//        
//        init(_ parent: GameRoomMainRepresentable) {
//            self.parent = parent
//        }
//    }
//}
