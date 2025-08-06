//
//  EventViewModel.swift
//  KKDollar-iOS
//
//  Created by lyborey on 10/8/23.
//

import Foundation

class EventViewModel: ObservableObject {
    @Published var eventList: [EventModel]?
    @Published var isLoading: Bool = true
    @Published var isEventFetched: Bool = false
    
    func getEventList(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: EventApiRouter.getEvent) { (res: ApiResponseDataModel<[EventModel]>) in
            if let datas = res.datas {
                self.eventList = datas
                completion()
            } else {
                completion()
            }
        } failure: { _ in
            debugPrint("failure")
            completion()
        }
    }
    
//    func getDataByLocalize(data: [PictureList]) -> PictureList? {
//        let id =  Configuration.userLanguage() == "zh-Hans"
//        ? 1 : Configuration.userLanguage() == "en"
//        ? 2 : Configuration.userLanguage() == "km-KH"
//        ? 3 : Configuration.userLanguage() == "ms"
//        ? 4 : Configuration.userLanguage() == "th"
//        ? 5 : 0
//        for item in data.reversed().filter({ $0.languageType == id }) {
//            return item
//        }
//        return data.count > 0 ? data.first : nil
//    }
}
