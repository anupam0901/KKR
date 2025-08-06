//
//  MyWalletViewModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 13/9/23.
//

import Foundation

class MyWalletViewModel: ObservableObject {
    @Published var walletList: [WalletListModel]?
    @Published var isLoading: Bool = false
    
    func getWalletList(completion: @escaping () -> Void) {
        RestApi.fetchData(urlRequest: MyWalletApiRouter.getWalletList) { (res: ApiResponseDataModel<[WalletListModel]>) in
            if let datas = res.datas {
                self.walletList = datas
            }
            completion()
            self.isLoading = false
        } failure: { err in
            // ToDo: need to handle the error messages here
            debugPrint("failure", err)
            completion()
            self.isLoading = false
        }
    }
}
