//
//  CustomBackButtonHeaderView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/08/23.
//

import SwiftUI

// MARK: New Update
extension View {
    func titleNav(title: String, isSubView: Bool = true) -> some View {
        self.navigationTitle(title)
            .navigationBarBackButtonHidden()
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: isSubView ? CustomBackButton() : nil)
    }
}

struct CustomBackButton: View {
    @Environment(\.presentationMode) var presentationMode
    var body: some View {
        Button(action: {
            self.presentationMode.wrappedValue.dismiss()
        }, label: {
            Image(systemName: "chevron.backward")
                .frame(width: 24, height: 24)
                .foregroundColor(Color.commonText)
        })
    }
}

// MARK: After replace above code for all place we can remove below code
struct CustomBackButtonHeaderView: View {
    var backButtonColor: Color = Color.statusBarDefault
    var title: String = ""
    var action: () -> Void = {}
    var body: some View {
        ZStack {
            Color.clear.edgesIgnoringSafeArea(.all)
            HStack {
                Button(action: action) {
                    Image("arrow_left")
                        .imageScale(.large)
                        .foregroundColor(backButtonColor)
                        .frame(width: 60, height: 50)
                }
                Spacer()
            }
            .frame(width: UIScreen.main.bounds.width)
            Text(title)
                .font(.headline)
                .foregroundColor(Color.statusBarDefault)
        }
        .frame(height: 50)
//        .onAppear {
//            // Change the appearance of the navigation bar
//            let appearance = UINavigationBarAppearance()
//            appearance.configureWithOpaqueBackground()
//            
//            let color = UIColor.commonBg
//            appearance.backgroundColor = color
//            appearance.shadowColor = .clear
//            
//            UINavigationBar.appearance().standardAppearance = appearance
//            UINavigationBar.appearance().scrollEdgeAppearance = appearance
//        }
    }
}

struct CustomBackButtonHeaderView_Previews: PreviewProvider {
    
    static var previews: some View {
        @State var isPresented: Bool = false
        CustomBackButtonHeaderView()
    }
}
