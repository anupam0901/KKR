//
//  GlobalDialogManager.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 10/12/24.
//

import Foundation
import SwiftUI

enum AlertType {
    case none
    case redEnvelope
    case prompMessage
}

class GlobalAlertManager: ObservableObject {
    @Published var alertType: AlertType = .none
    @Published var isAlertVisible: Bool = false
    @Published var title: String = ""
    @Published var subTitle: String = ""
    @Published var anncounement: AnnouncementModel?
    @Published var confirmButtonTitle: String = mobileConfirm.localizable
    @Published var cancelButtonTitle: String = mobileCancel.localizable
    @Published var showDoNotPrompt: Bool = false
    var haveCrossBtn: Bool = false
    var onConfirm: (() -> Void)?
    var onCancel: (() -> Void)?
    func showAlert(
        type: AlertType,
        title: String = "",
        subTitle: String = "",
        haveCrossBtn: Bool = false,
        confirmButtonTitle: String = mobileConfirm.localizable,
        cancelButtonTitle: String = mobileCancel.localizable,

        onConfirm: (() -> Void)? = nil,
        onCancel: (() -> Void)? = nil
    ) {
        hideAlert()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.alertType = type
            self.isAlertVisible = true
            self.title = title
            self.subTitle = subTitle
            self.haveCrossBtn = haveCrossBtn
            self.confirmButtonTitle = confirmButtonTitle
            self.cancelButtonTitle = cancelButtonTitle
            self.onConfirm = onConfirm
            self.onCancel = onCancel
        }
    }

    func hideAlert() {
        self.isAlertVisible = false
        self.alertType = .none
        
    }
}
