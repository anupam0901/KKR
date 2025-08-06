//
//  FlowLayout.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 7/2/25.
//

import SwiftUI

struct FlowLayout<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content

    @State private var height: CGFloat = 0

    var body: some View {
        VStack {
            GeometryReader { geometry in
                createWrappedContent(in: geometry.size.width)
                    .background(GeometryReader { proxy in
                        Color.clear.preference(key: FlowLayoutHeightKey.self, value: proxy.size.height)
                    })
            }
        }
        .onPreferenceChange(FlowLayoutHeightKey.self) { newHeight in
            height = newHeight
        }
        .frame(height: height) // Now it correctly wraps
    }

    private func createWrappedContent(in maxWidth: CGFloat) -> some View {
        var width: CGFloat = 0
        var rows: [[Data.Element]] = [[]]

        for item in items {
            let itemWidth: CGFloat = 50

            if width + itemWidth > maxWidth {
                width = itemWidth
                rows.append([item])
            } else {
                width += itemWidth
                rows[rows.count - 1].append(item)
            }
        }

        return VStack(spacing: 8) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                HStack(spacing: 8) {
                    ForEach(rows[rowIndex].indices, id: \.self) { columnIndex in
                        let item = rows[rowIndex][columnIndex]
                        content(item)
                    }
                }
                .frame(maxWidth: maxWidth, alignment: .center)
            }
        }
    }
}
struct FlowLayoutHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
