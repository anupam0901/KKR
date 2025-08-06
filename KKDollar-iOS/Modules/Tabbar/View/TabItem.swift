//
//  TabItem.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//
import SwiftUI
struct TabItem: View {
    let id = UUID()
    var label: String
    var activeIcon, icon: ImageResource
    var isSelected: Bool = false
    var isShowRippleIndex: Bool = true
    var isRedDot: Bool? = false
    var isHidden: Bool? = false
    var onTap: (() -> Void)?
    
    @State private var showRippleIndex: Bool = false
    var body: some View {
        if !(isHidden ?? false) {
            ZStack {
                ZStack(alignment: .topTrailing) {
                    VStack(spacing: 0) {
                        Image(isSelected ? activeIcon : icon)
                            .resizable()
                            .frame(width: 24, height: 24)
                            .padding(.bottom, 3)
                        CustomText(label,
                                   textColor: isSelected ? Color.main : Color.tabBarItem,
                                   font: isSelected ? .interBold(size: 10) : .interSemiBold(size: 10),
                                   lineLimit: 1)
                        if isSelected {
                            Circle()
                                .fill(Color.main)
                                .transition(.move(edge: .top))
                                .frame(width: 6, height: 6)
                                .padding(.top, 9)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .animation(nil, value: showRippleIndex)
                    if isRedDot ?? false {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 8, height: 8)
                            .padding(.trailing, 15)
                    }
                }
                .onTapGesture {
                    if isShowRippleIndex {
                        withAnimation {
                            showRippleIndex = true
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation(.easeInOut) {
                                showRippleIndex = false
                            }
                        }
                    }
                    onTap?()
                }
                
                if showRippleIndex {
                    Circle()
                        .fill(Color.gray.opacity(0.1))
                        .frame(width: 55, height: 55)
                        .animation(.easeOut, value: showRippleIndex)
                }
            }
        }
    }
}
