//
//  MemberView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 7/8/23.
//

import SwiftUI

struct MemberView: View {
    @EnvironmentObject var userDataManager: UserDataManager
    @EnvironmentObject var mainViewModel: MainViewModel
    @State var showActionSheet = false

    var body: some View {
        NavigationView {
            VStack {
                Text("Welcome \(UserDataManager.shared.getUserName())")
                Text("Login Status \(String(userDataManager.userLogInStatus))")
                Text("selectedTab \(String(mainViewModel.selectedTab))")
                Button("Logout") {
                    showActionSheet = true
                }
            }
            .actionSheet(isPresented: $showActionSheet) {
                ActionSheet(
                    title: Text("confirm_log_out".localizable),
                    message: Text(""),
                    buttons: [
                        .default(Text("confirm".localizable)) {
                            UserDataManager.shared.logoutUser()
                            mainViewModel.selectedTab = 0
                        },
                        .cancel() // Adds a cancel button
                    ]
                )
            }
        }
    }
}

struct MemberView_Previews: PreviewProvider {
    static var previews: some View {
        MemberView().environmentObject(UserDataManager.shared)
    }
}
