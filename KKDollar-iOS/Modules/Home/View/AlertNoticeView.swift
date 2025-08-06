//
//  AlertNoticeView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 23/08/23.
//

import SwiftUI
import Foundation

struct AlertNoticeView: View {
    @Binding var isPresented: Bool
    @Binding var noticeList: [AlertNoticeData]
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.01).ignoresSafeArea()
            VStack {
                VStack {
                    ZStack {
                        Image("icon_pupop_top_bg")
                            .resizable()
                            .frame(width: 250, height: 35)
                        Text("system_announcement".localizable)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.white)
                    }
                    .padding(.top, 25)
                    
                    ScrollView(showsIndicators: false) {
                        ForEach(0..<noticeList.count, id: \.self) { i in
                            VStack(spacing: 0) {
                                Text(noticeList[i].introduction)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 10)
                                    .font(.system(size: 15, weight: .medium))
                                    .lineSpacing(3)
                                    .foregroundColor(Color.textBlack)
                                
                                Text(noticeList[i].updateTime)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.bottom, 10)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(Color.gray.opacity(1))
                                
                                if i < noticeList.count - 1 {
                                    DashedLineSeparator()
                                        .frame(height: 1)
                                        .padding(.horizontal, 0)
                                }
                            }
                            .background(Color.white)
                        }
                        .padding(.horizontal, 14)
                    }
                    Button(action: {
                        isPresented = false
                        // Save notice ID to display only one time
                        UserPreference.shared.saveConfirmNoticeAlertIds(list: noticeList)
                    }, label: {
                        Text("confirm".localizable)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                    })
                    .background(
                        Image("addbank_btn_s")
                            .resizable()
                            .frame(width: 110, height: 50)
                    )
                    .padding(.bottom, 10)
                    .frame(width: 110, height: 35)
                }
                .background(Color.white)
                .cornerRadius(5)
            }
            .frame(width: 320, height: 380)
            .padding(.bottom, 30)
        }
        .background(TransparentView())
    }
}

struct DashedLineSeparator: View {
    var color: Color = .gray.opacity(0.3)
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let y = geometry.frame(in: .local).minY
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: geometry.size.width, y: y))
            }
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
            .foregroundColor(color)
        }
    }
}

struct AlertNoticeView_Previews: PreviewProvider {
    
    static var previews: some View {
        @State var isPresent: Bool = false
        @State var noticeList: [AlertNoticeData] = []
        
        AlertNoticeView(isPresented: $isPresent, noticeList: $noticeList)
    }
}
