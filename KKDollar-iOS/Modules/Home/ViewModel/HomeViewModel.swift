//
//  HomeViewModel.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation
import SwiftUI

class HomeViewModel: ObservableObject {
    @Published var banners: [BannerModel]?
    @Published var announcement: [AnnouncementModel]?
//    @Published var bottomImages: HomeBottomImageModel?
    @Published var rechargesImages: [String]?
    @Published var gamePlatformsImages: [String]?
    @Published var contactsInfoImages: [Contact]?
    @Published var serviceList: [ServiceModel]?
    @Published var fileBaseUrl: String?
    @Published var appLogoUrl: String = ""
    @Published var alertNoticeData: [AlertNoticeData] = []
    @Published var activityList: PictureList?
    @Published  var delayTime: Int = 0
    @Published  var animationOffTime: Int = 0
    var timerApiCall: Timer?
    
    @Published var isShowRegisterButton: Bool = false 
    @Published var isWmGame: Bool = false 
    @Published var titleGame: String = "" // remove later

    @Published var selectedGame: Items?
    @Published var platformId: Int = 0
    @Published var perRedPackCeilings: Int = 0

    @Published var showGameFilter: Bool = false
    @Published var gameViewasList: Bool = true
    @Published var draggedPlatform: GamePlatformModel?
    @Published var draggedGame: Items?
    
    @Published var isSupportFetch: Bool = false
    @Published var isAnnoucementLoading: Bool = false
    
    @Published var telegramList: [TelegramBotModel]?
    
    @Published var showActionSheet: Bool = false
    @Published var showRainAnimationView: Bool = false
    
    @Published var arrCountryCode: [CountryCodeModel] = []

    @Published var baccaratHeight: CGFloat = 0
    @Published var isGameRoom = false
    @Published var isCountryCodeFetch = false
    @Published var gameRoomIndex: Int = 0
    @Published var remainingTime: CGFloat = 5
    
    @Published var firstAnnouncement: Bool = false
    
    func getBanner(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.getBanner) { (data: ApiResponseDataModel<[BannerModel]>) in
            self.banners = data.datas
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    
    func getAnnouncement(completion: @escaping () -> Void) {
        isAnnoucementLoading = true
        RestApi.fetchData(urlRequest: HomeApiRouter.announcement) { (data: ApiResponseDataModel<[AnnouncementModel]>) in
            self.announcement = data.datas
            self.isAnnoucementLoading = false
            completion()
        } failure: { err in
            debugPrint("failure", err)
            self.isAnnoucementLoading = false
            completion()
        }
    }
    
    func getHomeBottomImages(completion: @escaping () -> Void) {
        let group = DispatchGroup()
        
        group.enter()
        RestApi.fetchData(urlRequest: HomeApiRouter.rechargeMethodImage) { (data: ApiResponseDataModel<[String]>) in
            self.rechargesImages = data.datas
            group.leave()
        } failure: { err in
            debugPrint("failure", err)
            group.leave()
        }
        
        group.enter()
        RestApi.fetchData(urlRequest: HomeApiRouter.gamePlatformImage) { (data: ApiResponseDataModel<[String]>) in
            self.gamePlatformsImages = data.datas
            group.leave()
        } failure: { err in
            debugPrint("failure", err)
            group.leave()
        }
        
        group.enter()
        RestApi.fetchData(urlRequest: HomeApiRouter.contactInfoImage) { (data: ApiResponseDataModel<[Contact]>) in
            self.contactsInfoImages = data.datas
            group.leave()
        } failure: { err in
            debugPrint("failure", err)
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion()
        }
    }
    
    func getServiceList(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.getService) { (res: ApiResponseDataModel<[ServiceModel]>) in
            if let datas = res.datas {
                self.serviceList = datas
                completion()
            } else {
                completion()
            }
        } failure: { err in
            debugPrint("failure: \(err)")
            completion()
        }
    }
    
    private func getFileServerUrl() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getFileServerUrl) { (data: FileServerUrlModel) in
            self.fileBaseUrl = data.data
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func getAlertNotice(completion: @escaping (Bool) -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.getAlertNotice) { (data: AlertNoticeResponseModel) in
            if data.code == 0 {
                self.alertNoticeData = data.data
                completion(true)
            } else {
                debugPrint("Error", data.msg)
                completion(false)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    private func getAppLogoFromUrl() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getLogImageUrlApp) { (data: AppLogoResponseModel) in
            if data.code == 0, let filePath = data.data {
                UserPreference.shared.setLogoImageUrl(path: filePath)
                if let logoPath = UserPreference.shared.getLogoImageUrl() {
                    self.appLogoUrl = logoPath
                }
            } else {
                debugPrint("Error", data.msg)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func setTimerToCallApis() {
        if !UserDataManager.shared.isUserLoggedIn() {
            return
        }
        self.findRegistrationActivity()
    }
    
    func findRegistrationActivity() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getFindRegisterActivityInfo) { (data: ApiResponseDataModel<RegisterActivityInfoDataModel>) in
            if data.code == 0 {
                self.findRechargeActivityInfo()
            } else {
                debugPrint("Error at file :\(#file) Line:\(#line)", data.message)
                UserDataManager.shared.logoutUser(isAutoLogout: true)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func findRechargeActivityInfo() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getFindRechargeActivityInfo) { (data: ApiResponseDataModel<RegisterActivityInfoDataModel>) in
            if data.code != 0 {
                UserDataManager.shared.logoutUser(isAutoLogout: true)
                debugPrint("Error at file :\(#file) Line:\(#line)", data.message)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func getFindBuoyActivityList() {
        RestApi.fetchData(urlRequest: HomeApiRouter.findBuoyActivityList) { (data: ApiResponseDataModel<[PictureList]>) in
            if let value = data.datas {
                self.activityList = value.filter({ $0.displayStatus == 1}).first
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func getTelegramList(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: HomeApiRouter.getTelegramBot) { (res: ApiResponseDataModel<[TelegramBotModel]>) in
            if let datas = res.datas {
                self.telegramList = datas
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }

    func getCountryCode(completion: @escaping () -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: RegistrationRouter.getCountryCode) { (data: ApiResponseDataModel<[CountryCodeModel]>) in
            if data.code == 0 {
                if let codes = data.datas {
                    self.arrCountryCode = codes
                    self.isCountryCodeFetch = true
                    CustomLoader.hide()
                    completion()
                }
            } else {
                CustomLoader.hide()
                AlertMessage.shared.showAlert(title: mobileAlert.localizable, message: data.message)
                self.arrCountryCode = []
                self.isCountryCodeFetch = false
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            CustomLoader.hide()
            self.arrCountryCode = []
            self.isCountryCodeFetch = false
            completion()
        }
    }
}
