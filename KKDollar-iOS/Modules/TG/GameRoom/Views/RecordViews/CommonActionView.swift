//
//  CommonActionView.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 09/07/25.
//
import SwiftUI

enum PickerType {
    case start, end
}
struct CommonActionView: View {
    @State var selectedDayFromMenu: DateSelectedType
    let buttons: [ButtonType]
    let onButtonTap: (Int) -> Void
    let onMenuSelect: (Int, String) -> Void

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(buttons.enumerated()), id: \.offset) { index, type in
                Group {
                    switch type {
                    case .button(let title):
                        Button(action: {
                            onButtonTap(index)
                        }, label: {
                            HStack {
                                Text(title)
                                    .foregroundColor(.white)
                                    .font(.roboto(size: 14))
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.white)
                            }
                            .padding(.vertical)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 1)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.white, lineWidth: 1)
                            )
                        })
                        
                    case .menu(_, let items):
                        Menu {
                            ForEach(items.indices, id: \.self) { index in
                                Button {
                                    switch index {
                                    case 0:
                                        selectedDayFromMenu = .today
                                    case 1:
                                        selectedDayFromMenu = .yesterday
                                    case 2:
                                        selectedDayFromMenu = .lastWeek
                                    case 3:
                                        selectedDayFromMenu = .last30Days
                                    default:
                                        break
                                    }
                                    onMenuSelect(index, items[index])
                                } label: {
                                    Text(items[index])
                                        .foregroundColor(.black)
                                        .font(.roboto(size: 14))
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(.vertical, 1)
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedDayFromMenu.rawValue.localizable)
                                    .font(.roboto(size: 14))
                                    .foregroundColor(.black)
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.black)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical)
                            .background(Color.gameRoomGold) // Set button background to white
                            .cornerRadius(8)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 44)
    }
}
