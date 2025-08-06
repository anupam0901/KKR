//
//  LaunchScreenViewModel.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 20/12/24.
//

import Foundation

class LaunchScreenViewModel: ObservableObject {
    
    @Published var isShowAppUpdateView: Bool = false
    @Published var appUpdateData: AppUpdateModel?
    
    func getAppVersionDetails(completion: @escaping (_ isShowAppUpdate: Bool) -> Void) {
        CustomLoader.show(autoHide: true)
        RestApi.fetchData(urlRequest: MainApiRouter.getAppVersion) { (res: ApiResponseDataModel<AppUpdateModel>) in
            if let appInfo = res.datas {
                self.appUpdateData = appInfo
                if let apiAppVersion = appInfo.version {
                    let floatValueAPI = Float(apiAppVersion.replacingOccurrences(of: ".", with: "")) ?? 0.0
                    
                    let appVersion = "\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] ?? 0.0)"
                    let floatValueApp = Float(appVersion.replacingOccurrences(of: ".", with: "")) ?? 0.0
                    if floatValueAPI > floatValueApp {
                        debugPrint("App version:\(floatValueApp) Update New version Available", floatValueAPI)
                        if UserDataManager.shared.readLocalisationFile() != nil {
                            CustomLoader.hide()
                            completion(true)
                        } else {
                            self.getTranslationData { _ in
                                CustomLoader.hide()
                                completion(true)
                                debugPrint("Call language API Done")
                            }
                        }
                    } else {
                        debugPrint("App version:\(floatValueApp) App Update not available API App version", floatValueAPI)
                        CustomLoader.hide()
                        completion(false)
                    }
                } else {
                    debugPrint("displayVersion not abailable", appInfo)
                    CustomLoader.hide()
                    completion(false)
                }
            } else {
                CustomLoader.hide()
                completion(false)
            }
        } failure: { _ in
            debugPrint("failure")
            CustomLoader.hide()
            completion(false)
        }
    }
    
    func getTranslationData(completion: @escaping (_ isFinishApi: Bool) -> Void) {
        RestApi.fetchData(urlRequest: MainApiRouter.translation) { (data: ApiResponseDataModel<[String: String]>) in
            if let data = data.datas {
                UserDataManager.shared.saveLocalisationFile(jsonResponse: data)
            }
            completion(true)
        } failure: { err in
            // TODO: need to handle the error messages here
            debugPrint("failure", err)
            completion(true)
        }
    }
}
