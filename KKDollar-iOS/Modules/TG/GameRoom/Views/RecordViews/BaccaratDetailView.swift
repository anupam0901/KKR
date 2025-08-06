//
//  BaccaratDetailView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 03/07/25.
//

import SwiftUI

struct BaccaratDetailView: View {
    let resultDetails: PageResultData
    @EnvironmentObject var gameRoomVM: GameRoomViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 0) {
            // Title
            HStack {
                Text("Details".localizable)
                    .foregroundColor(.gameRoomGold)
                    .font(.robotoBold(size: 17))
                    .padding(.leading)
                Spacer()
                Button(action: {
                    // Handle back
                    presentationMode.wrappedValue.dismiss()
                }, label: {
                    Image(systemName: "xmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.gameRoomGold)
                        .padding()
                })
                .buttonStyle(.plain)
            }
            Divider().frame(height: 1).background(Color.gameRoomGold)
                .padding(.horizontal, 12)
            
            // Header Info
            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("bet time".localizable)
                            .foregroundColor(.commonDarkGray)
                            .font(.roboto(size: 10))
                            .frame(width: 100, alignment: .leading)
                        Text("\(resultDetails.betTime ?? "")")
                            .foregroundColor(.white)
                            .font(.roboto(size: 10))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    HStack {
                        Text("Settlement time".localizable)
                            .foregroundColor(.commonDarkGray)
                            .font(.roboto(size: 10))
                            .frame(width: 100, alignment: .leading)
                        Text("\(resultDetails.calcTime ?? "")")
                            .foregroundColor(.white)
                            .font(.roboto(size: 10))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    HStack {
                        Text("Table Number".localizable)
                            .foregroundColor(.commonDarkGray)
                            .font(.roboto(size: 10))
                            .frame(width: 100, alignment: .leading)
                        Text("\(resultDetails.tableNo ?? "")")
                            .foregroundColor(Color(hex: "A8CF45"))
                            .font(.roboto(size: 10))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    HStack {
                        Text("Shoe Number".localizable)
                            .foregroundColor(.commonDarkGray)
                            .font(.roboto(size: 10))
                            .frame(width: 100, alignment: .leading)
                        Text("\(resultDetails.bootNo ?? "")")
                            .foregroundColor(Color(hex: "A8CF45"))
                            .font(.roboto(size: 10))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    HStack {
                        Text("Game Number".localizable)
                            .foregroundColor(.commonDarkGray)
                            .font(.roboto(size: 10))
                            .frame(width: 100, alignment: .leading)
                        Text("\(resultDetails.roundNo ?? "")")
                            .foregroundColor(Color(hex: "A8CF45"))
                            .font(.roboto(size: 10))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text(resultDetails.gameName?.uppercased() ?? "-")
                        .foregroundColor(Color(hex: "00AAE7"))
                        .font(.robotoBold(size: 14))
                }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10).stroke(Color.yellow))
            .padding()
            
            // Table Header
            HStack {
                Text("How to play".localizable).frame(maxWidth: .infinity, alignment: .center)
                Text("Bet".localizable).frame(maxWidth: .infinity, alignment: .center)
                Text("Effective bet".localizable).frame(maxWidth: .infinity, alignment: .center)
                Text("Win or lose".localizable).frame(maxWidth: .infinity, alignment: .center)
            }
            .foregroundColor(.white)
            .font(.roboto(size: 10))
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .background(Color.black)
            .padding(.horizontal, 12)
            
            // Table Rows
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(gameRoomVM.recordDetailsList.enumerated()), id: \.offset) { index, item in
                        HStack(spacing: 0) {
                            Text("\(item.playName ?? "")").frame(maxWidth: .infinity, alignment: .center)
                                .foregroundColor(.white)
                            Text("\((item.betMoney ?? 0.0).afterDecimal2Digit)").frame(maxWidth: .infinity, alignment: .center)
                                .foregroundColor(.white)
                            Text("\((item.betValidMoney ?? 0.0).afterDecimal2Digit)").frame(maxWidth: .infinity, alignment: .center)
                                .foregroundColor(.white)
                            Text("\((item.winLossMoney ?? 0.0).afterDecimal2Digit)").frame(maxWidth: .infinity, alignment: .center)
                                .foregroundColor((item.winLossMoney ?? 0.0) > 0 ? .green : ((item.winLossMoney ?? 0.0) < 0 ? .red : .gray))
                        }
                        .font(.roboto(size: 10))
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .background(index % 2 == 0 ? Color(hex: "323232") : Color(hex: "282828"))
                    }
                }
            }
            .padding(.horizontal, 12)
            Spacer()
        }
        .background(Color.sheetsBg)
        .onAppear {
            print("BaccaratDetailView  tableNo: \(resultDetails.tableNo ?? "----")")
            gameRoomVM.recordDetailsList.removeAll()
            gameRoomVM.getRecordDetail(data: resultDetails) { isSuccess in
                print("getRecordDetail isSuccess: \(isSuccess)")
            }
        }
    }
}
