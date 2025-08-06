//
//  GameView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 28/8/23.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct GameCategoryCardView: View {
    var model: GamesList
    var isSelected: Bool
    var onTap: () -> Void
    
    @State private var scale = 1.0
    var body: some View {
        ZStack {
            if isSelected {
                Image(.gameCategoryBGS)
                    .resizable()
                    .cornerRadius(5)
                    .scaleEffect(self.scale)
                    .animation(.linear(duration: 0.3), value: self.scale)
            } else {
                Image(.gameCategoryBGN)
                    .resizable()
                    .cornerRadius(5)
            }
            
            Button {
                onTap()
                self.scale += 0.05
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.scale -= 0.05
                }
            } label: {
                VStack(spacing: 3) {
                    Image(model.imageName)
                        .resizable()
                        .frame(width: 24, height: 24)
                    
                    Text(model.name)
                        .font(.robotoBlack(size: 8))
                        .foregroundColor(isSelected ? .white : Color.categoryTitle)
                        .padding(2)
                        .multilineTextAlignment(.center)
                }
            }
        }.frame(width: 50, height: 50)
    }
}

struct DropViewDelegate<T: Equatable>: DropDelegate {
    let platform: T
    @Binding var selectedIndex: Int
    @Binding var platforms: [T]
    @Binding var draggedPlatform: T?
    
    func performDrop(info: DropInfo) -> Bool {
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedPlatform = draggedPlatform else { return }
        
        if draggedPlatform != platform {
            if let fromIndex = platforms.firstIndex(of: draggedPlatform),
               let toIndex = platforms.firstIndex(of: platform) {
                withAnimation {
                    platforms.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
                }
                if fromIndex == selectedIndex {
                    selectedIndex = toIndex
                }
            }
        }
    }
    
    func dropUpdated(info: DropInfo) -> DropProposal? {
        return DropProposal(operation: .move)
    }
    
    func dropExited(info: DropInfo) {}
}
