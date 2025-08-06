//
//  TGSwitchView.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 06/05/25.
//

import SwiftUI

enum SwitchType: String {
    case live
    case road
}

struct TGSwitchView: View {
    @AppStorage("isBlur") var isBlur: Bool = false
    @Binding var openSwithcView: Bool
    @Binding var selectedMode: SwitchViewMode
    @AppStorage("isDarkMode") private var isDarkMode = false
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var onSelect: (SwitchViewMode) -> Void
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                CustomText("Switch View".localizable, textColor: .commonText, font: .interMedium(size: 20))
                Spacer()
                Button {
                    isBlur = false
                    openSwithcView = false
                    
                } label: {
                    Image(systemName: "xmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                        .foregroundStyle(.commonText)
                }
            }.padding(.top, 20)
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(SwitchViewMode.allCases) { mode in
                    VStack(spacing: 0) {
                        ZStack {
                            Image(mode.imageName(isDarkMode: isDarkMode))
                                .resizable()
                                .scaledToFit()
                            
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(selectedMode == mode ? .switchSelectedBorder : .clear, lineWidth: 1)
                        }
                        CustomText(mode.title.localizable, textColor: .commonText, font: .interMedium(size: 14)).padding(.top, 10)
                        
                    }
                    .onTapGesture {
                        if selectedMode != mode {
                            onSelect(mode)
                        } else {
                            isBlur = false
                            openSwithcView = false
                        }
                    }
                }
            }.padding(.top, 6)
            Spacer()
        }
        .padding(.horizontal, 12)
        .background(Color.commonBg)
        .frame(maxHeight: .infinity)
    }
}

enum SwitchViewMode: String, CaseIterable, Identifiable {
    case live, bigRoad, dealerRoad, light
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .live: return mobileLiveMode
        case .bigRoad: return mobileBigRoadMode
        case .dealerRoad: return mobileDealerRoadMode
        case .light: return mobileLightMode
        }
    }
    
    func imageName(isDarkMode: Bool) -> String {
        let suffix = isDarkMode ? "_dark" : "_light"
        
        switch self {
        case .live: return "switchViewLiveMode"
        case .bigRoad: return "switchViewRoadMode" + suffix
        case .dealerRoad: return "dealerRoadLightMode" + suffix
        case .light: return "lightMode" + suffix
        }
    }
}
