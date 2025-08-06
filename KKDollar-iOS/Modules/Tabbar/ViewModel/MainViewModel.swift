//
//  MainViewModel.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 23/08/23.
//

import SwiftUI
import Contacts

class MainViewModel: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var activityId: Int = 0
    @Published var version: [VersionModel]? // Need to implement force to update logic
    @Published var isPushService: Bool = false
    @Published var showActionSheet = false
    @Published var isRedDotRolling = false
    @Published var isBlur = false
    @Published var activityStartTime: Int = 0
    // Login & Register UI
    @Published var passwordSwitch: Bool = false
    @Published var verificationCode: Bool = false
    @Published var accountSwitch: Bool = false
//    @Published var timer: Timer?
    private var timer: DispatchSourceTimer?
    @Published var accountLogin: Bool = false
    @Published var phoneLogin: Bool = false
    @Published var phoneLoginWay: String = ""
    
    @Published var showGameList = false
    @Published var showWebView = false
    @Published var showThirdGame = false
    @Published var arrLanguages: [LanguageListModel] = []
    @Published var arrOnGoingActivity: [OnGoingActivity]?
    var translations: [String: String]?
    @Published var timeline: String = ""
    @Published var isMainLoading: Bool = true
    @Published var isMainFetched: Bool = false
    @Published var tgExitChange: Bool = false
    @Published var isToolbarLoading: Bool = false
    @Published var isHomeLoading: Bool = true
    @Published var isRedEnvelopActive: Bool = false
    @Published var isActivityDetailApiCalled: Bool = false

    var allowedLandscape: Bool = false
    
    // MARK: New code
    func getMerchantInfoByDomainName(success: @escaping () -> Void, failure: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.getMerchantInfoByDomainName) { (res: ApiResponseDataModel<MainInfoModel>) in
            if let data = res.datas {
                if data.merchantCode != nil {
//                    UserDataManager.shared.merchantCode = merchantCode
                    UserDataManager.shared.domainName = data.domainName ?? ""
                    UserDataManager.shared.merchantId = data.merchantID  ?? 0
                    if let currency = data.currency, !currency.isEmpty {
                        UserPreference.shared.setMoneySymbolFromServer(symbol: currency.first?.symbol ?? "$")
                        UserPreference.shared.setMoneyCodeFromServer(code: currency.first?.currencyCode ?? "USD")
//                        Datamanager.shared.currencySymbol = currency.first?.symbol ?? "$"
//                        Datamanager.shared.currencyCode = currency.first?.currencyCode ?? "USD"
                    } else {
                        UserPreference.shared.setMoneySymbolFromServer(symbol: "$")
                        UserPreference.shared.setMoneyCodeFromServer(code: "USD")
//                        Datamanager.shared.currencySymbol = "$"
//                        Datamanager.shared.currencyCode = "USD"
                    }
                    
                    Configuration.isTelegramRechargeActive = data.telegramRecharge.isIOSAvailable
                    Configuration.isRechargeConfigOnlineActive = data.rechargeConfigOnline.isIOSAvailable
                    Configuration.isRechargeConfigOfflineActive = data.rechargeConfigOffline.isIOSAvailable
                    Configuration.isRechargeConfigVirtualCoinActive = data.rechargeConfigVirtualCoin.isIOSAvailable
                    Configuration.isDepositConfigBankcardActive = data.depositConfigBankcard.isIOSAvailable
                    Configuration.isDepositConfigVirtualCoinActive = data.depositConfigVirtualCoin.isIOSAvailable
                    
                    UserPreference.shared.setLogoImageUrl(path: data.logoPath ?? "")
                    Configuration.iosQRLink = data.apkAddressIos ?? ""
                    Configuration.maxbankCardLimitMaster = data.maxSupportedBankCard ?? 0
                    Configuration.androindQRLink = data.apkAddressAndroid ?? ""
                    self.arrOnGoingActivity = data.onGoingActivity ?? []
                    Configuration.otpExpireTime = data.otpCodeSecond ?? 60
                    Configuration.withdrawalMinMoney = data.withdrawalMinMoney ?? ""
                    Configuration.withdrawalMaxMoney = data.withdrawalMaxMoney ?? ""
                    success()
                } else {
                    failure()
                }
            } else {
                failure()
            }
        } failure: { err in
            debugPrint("failure", err)
            failure()
        }
    }
    
    func getLanguageList(success: @escaping () -> Void, failure: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.languages) { (data: ApiResponseDataModel<[LanguageListModel]>) in
            if let arrLang = data.datas {
                self.arrLanguages = arrLang
                let userLang = UserPreference.shared.getLanguageSource()
                
                // For first launch this condition will satisfy
                if UserPreference.shared.getLanguageObj() == nil {
                    if self.arrLanguages.count > 0 {
                        Configuration.selectedLanguage = self.arrLanguages[0]
                        UserPreference.shared.setLanguageObj(obj: self.arrLanguages[0])
                    }
                    for lang in self.arrLanguages {
                        if let langName = lang.languageCode {
                            if langName.contains(userLang) {
                                Configuration.selectedLanguage = lang
                                UserPreference.shared.setLanguageObj(obj: lang)
                                break
                            } else if langName.hasPrefix(userLang) {
                                Configuration.selectedLanguage = lang
                                UserPreference.shared.setLanguageObj(obj: lang)
                                break
                            }
                        }
                    }
                } else {
                    Configuration.selectedLanguage = UserPreference.shared.getLanguageObj()
                }
                success()
            } else {
                failure()
            }
        } failure: { err in
            debugPrint("failure", err)
            failure()
        }
    }
    
    func getKeyTranslations(success: @escaping () -> Void, failure: @escaping (String) -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.translation) { (data: ApiResponseDataModel<[String: String]>) in
            if let data = data.datas {
                keyTranslations = data
                Configuration.isLanguageKey = true
                UserDataManager.shared.saveLocalisationFile(jsonResponse: data)
                success()
            } else {
                failure(data.message)
            }
        } failure: { err in
            debugPrint("failure", err)
            failure(err.errorDescription)
        }
    }
    
    private func getImageServerFilePath() {
        RestApi.fetchData(urlRequest: MainApiRouter.getImageServerPath) { (data: ApiResponseDataModel<String>) in
            if data.code == 0, let path = data.datas {
                UserPreference.shared.setImageServerPath(path: path)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    private func getImageAppLogoFilePath() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getLogImageUrlApp) { (data: ApiResponseDataModel<String>) in
            if data.code == 0, let path = data.datas {
                UserPreference.shared.setLogoImageUrl(path: path)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    private func getMoneySymbol() {
        RestApi.fetchData(urlRequest: HomeApiRouter.getMoneySymbol) { (data: ApiResponseDataModel<String>) in
            if data.code == 0, let moneySymbol = data.datas {
                UserPreference.shared.setMoneySymbolFromServer(symbol: moneySymbol)
            }
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func saveVisitsDevice() {
        RestApi.fetchData(urlRequest: MainApiRouter.saveVisitsDevice) { (data: ApiResponseDataModel) in
            self.version = data.datas
        } failure: { err in
            debugPrint("failure", err)
        }
    }
    
    func findPhoneLoginSwitchWithCompletion(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.findPhoneLoginSwitch) { (data: ApiResponseDataModel<LoginSwitchDataModel>) in
            if let responce = data.datas {
                self.accountLogin = responce.accountLogin ?? false
                self.phoneLogin = responce.phoneLogin  ?? false
                self.phoneLoginWay = responce.phoneLoginWay ?? ""
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    
    func checkVerificationSwitchNewWithCompletion(completion: @escaping () -> Void) {
        
        RestApi.fetchData(urlRequest: MainApiRouter.checkVerificationSwitchNew) { (data: ApiResponseDataModel<VerificationSwitchDataModel>) in
            if let responce = data.datas {
                self.passwordSwitch = responce.passwordSwitch ?? false
                self.verificationCode = responce.verificationCode  ?? false
                self.accountSwitch = responce.accountSwitch  ?? false
            }
            completion()
        } failure: { err in
            debugPrint("failure", err)
            completion()
        }
    }
    func getTodayRainTimes(time: Int, arrRedEnvelop: [RedPackRainTimes]) -> (isStarted: Bool, upcomingEvent: Bool) {
        let today = getCurrentDateStr()
        let currentTime = Date()
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        timeFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        if let todayRainTime = arrRedEnvelop.first(where: { $0.dataStr == today }) {
            let isStarted = todayRainTime.times?.contains { $0.status == 0 } ?? false
            
            if let nextEvent = todayRainTime.times?.first(where: { $0.status == -1 }) {
                if let eventTime = timeFormatter.date(from: nextEvent.timeStr ?? "") {
                    var upcomingDateComponents = Calendar.current.dateComponents([.year, .month, .day], from: currentTime)
                    upcomingDateComponents.timeZone = TimeZone.current
                    upcomingDateComponents.hour = Calendar.current.component(.hour, from: eventTime)
                    upcomingDateComponents.minute = Calendar.current.component(.minute, from: eventTime)
                    
                    let upcomingTime = Calendar.current.date(from: upcomingDateComponents)
                    
                    let alertTime = Calendar.current.date(byAdding: .minute, value: -(time), to: upcomingTime!)
                    
                    if let alertTime = alertTime, currentTime >= alertTime {
                        return (isStarted: isStarted, upcomingEvent: true)
                    }
                }
            }
            
            return (isStarted: isStarted, upcomingEvent: false)
        }
        
        return (isStarted: false, upcomingEvent: false)
    }
    
    func getCurrentTimeStr() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        let currentTime = dateFormatter.string(from: Date())
        return currentTime
    }
    
    func getCurrentDateStr() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
    
    func startTimer(seconds: Int) {
        activityStartTime = seconds
        Configuration.isCountdownFinish = false

        timer?.cancel()
        timer = nil

        let queue = DispatchQueue(label: "com.kkdollar.timer", qos: .background)

        timer = DispatchSource.makeTimerSource(queue: queue)
        timer?.schedule(deadline: .now(), repeating: 1.0)

        timer?.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            if self.activityStartTime > 0 {
                self.activityStartTime -= 1
            } else {
                self.timer?.cancel()
                self.timer = nil
                Configuration.isCountdownFinish = true
                isRedEnvelopActive = true
            }
        }
        timer?.resume()
    }
    
    func formatTime() -> String {
        let minutes = activityStartTime / 60
        let seconds = activityStartTime % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
