//
//  GameRecordsMainView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 01/07/25.
//

import SwiftUI

// MARK: - Tab Enum
enum RecordTab {
    case betting
    case accountChange
}

enum DateSelectedType: String {
    case today = "Today"
    case yesterday = "Yesterday"
    case lastWeek = "Last 7 days"
    case last30Days = "Last 30 days"
    case customDate
}

struct RecordsContainerView: View {
    @EnvironmentObject var gameRoomVm: GameRoomViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var casinoData: PBTableWrapper?
    var lobbyCurrency: String
    @State private var isOpenFilterScreen: Bool = false

    @State private var selectedTab: RecordTab = .betting
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()
            Color.recordBg
            
            VStack(spacing: 0) {
                // Header
                HStack(alignment: .center) {
                    Button(action: {
                        // Handle back
                        presentationMode.wrappedValue.dismiss()
                    }, label: {
                        Image("back")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(.gameRoomGold)
                            .padding()
                    })
                    .buttonStyle(.plain)
                    
                    Spacer()
                    Text("Game Report".localizable)
                        .font(.headline)
                        .foregroundColor(.gameRoomGold)
                    Spacer()

                    if selectedTab == .betting {
                        ZStack(alignment: .topTrailing) {
                            Button(action: {
                                // Handle button action
                                print("Filter button tapped")
                                isOpenFilterScreen = true
                            }, label: {
                                Image("filterRecord") // Filter icon
                                    .resizable()
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.gameRoomGold)
                            })
                            
                            if gameRoomVm.filterCount > 0 {
                                Text("\(gameRoomVm.filterCount)")
                                    .font(.caption)
                                    .foregroundColor(.black)
                                    .padding(6)
                                    .background(Circle().fill(Color.gameRoomGold))
                                    .offset(x: 10, y: -10)
                            }
                        }
                        .padding(.trailing, 16)
                    } else {
                        Color.clear
                        .frame(width: 45, height: 30)
                    }
                }
                
                Divider().frame(height: 1).background(Color.gameRoomGold)
                
                // Tab Selector
                HStack(spacing: 10) {
                    Button(action: {
                        selectedTab = .betting
                    }, label: {
                        Text("Betting record".localizable)
                            .font(.robotoBold(size: 14))
                            .buttonStyle(.plain)
                            .foregroundColor(selectedTab == .betting ? .black : .white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selectedTab == .betting ? Color.gameRoomGold : Color.inactiveBg)
                            .cornerRadius(4)
                    })
                    
                    Button(action: {
                        selectedTab = .accountChange
                    }, label: {
                        Text("Account Change Record".localizable)
                            .font(.robotoBold(size: 14))
                            .foregroundColor(selectedTab == .accountChange ? .black : .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical)
                            .padding(.horizontal, 2)
                            .background(selectedTab == .accountChange ? Color.gameRoomGold : Color.inactiveBg)
                            .cornerRadius(4)
                    })
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 10)
                
                // Conditional View Loading
                if selectedTab == .betting {
                    BettingRecordView(isOpenFilterScreen: $isOpenFilterScreen, casinoData: casinoData, lobbyCurrency: lobbyCurrency)
                        .environmentObject(gameRoomVm)
                } else {
                    AccountChangeRecordView()
                        .environmentObject(gameRoomVm)
                }
                
                Spacer()
            }
            .onAppear {
//                print("casinoDataModel tableNo: \(casinoData?.gameTableInfoVo?.tableNo ?? "")")
                print("casinoDataModel tableNo: \(casinoData?.tableNo ?? "")")
            }
        }
        .preferredColorScheme(.dark)
    }
}
