//
//  SwiftUIWheelPicker.swift
//  PickerSpiningiOS
//
//  Created by Brilliant Dev on 1/8/24.
//

import Foundation
import SwiftUI
import AudioToolbox

public enum WidthOption {
    case visibleCount(Int)
    case fixed(CGFloat)
    case ratio(CGFloat)
}

public struct SwiftUIWheelPicker<Content: View, Item>: View {
    
    private var items: Binding<[Item]>
    let contentBuilder: (Item) -> Content
    @Binding var position: Int
    var onTap: (Int) -> Void
    @GestureState private var translation: CGFloat = 0
    private var contentWidthOption: WidthOption = .visibleCount(5)
    private var sizeFactor: CGFloat = 1
    private var alphaFactor: Double = 1
    private var spacing: CGFloat = 10 // Default spacing
    private var edgeLeftView: AnyView?
    private var edgeLeftWidth: WidthOption?
    private var edgeRightView: AnyView?
    private var edgeRightWidth: WidthOption?
    private var centerView: AnyView?
    private var centerViewWidth: WidthOption?
    private var onValueChanged: ((Item) -> Void)?
    
    public init(_ position: Binding<Int>, items: Binding<[Item]>, @ViewBuilder content: @escaping (Item) -> Content, onTap: @escaping (Int) -> Void) {
        self.items = items
        self._position = position
        self.contentBuilder = content
        self.onTap = onTap
    }
    
    public init(_ position: Binding<Int>, items: [Item], @ViewBuilder content: @escaping (Item) -> Content, onTap: @escaping (Int) -> Void) {
        self.items = Binding.constant(items)
        self._position = position
        self.contentBuilder = content
        self.onTap = onTap
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: Alignment(horizontal: .leading, vertical: .top)) {
                HStack(spacing: spacing) {
                    ForEach(0..<items.wrappedValue.count, id: \.self) { position in
                        drawContentView(position, geometry: geometry)
                    }
                }
                .frame(width: geometry.size.width, alignment: .leading)
                .offset(x: calculateOffset(geometry))
                .animation(.interactiveSpring(), value: self.position + 1)
                .animation(.interactiveSpring(), value: translation)
                .clipped()
                
                if let view = edgeLeftView, let width = edgeLeftWidth {
                    view.frame(width: calcContentWidth(geometry, option: width), height: geometry.size.height, alignment: .center)
                }
                if let view = edgeRightView, let widthOption = edgeRightWidth {
                    let width = calcContentWidth(geometry, option: widthOption)
                    view
                        .offset(x: geometry.size.width - width)
                        .frame(width: width, height: geometry.size.height, alignment: .center)
                }
                if let view = centerView, let widthOption = centerViewWidth {
                    let width = calcContentWidth(geometry, option: widthOption)
                    view
                        .offset(x: geometry.size.width / 2 - width / 2)
                        .frame(width: width, height: geometry.size.height, alignment: .center)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .contentShape(Rectangle())
            .highPriorityGesture(
                DragGesture().updating(self.$translation) { value, state, _ in
                    state = value.translation.width
                }
                .onEnded { value in
                    let offset = value.translation.width / self.calcContentWidth(geometry, option: contentWidthOption)
                    let newIndex = (CGFloat(self.position) - offset).rounded()
                    self.position = min(max(Int(newIndex), 0), self.items.wrappedValue.count - 1)
                    self.onValueChanged?(items.wrappedValue[self.position])
                    let soundID: SystemSoundID = 1467
                    AudioServicesPlayAlertSound(soundID)
                }
            )
        }
    }
    
    // New function to calculate offset considering spacing and centering
    private func calculateOffset(_ geometry: GeometryProxy) -> CGFloat {
        let contentWidth = self.calcContentWidth(geometry, option: contentWidthOption)
        let totalSpacing = CGFloat(items.wrappedValue.count - 1) * spacing
        let _ = CGFloat(items.wrappedValue.count) * contentWidth + totalSpacing
        let visibleOffset = geometry.size.width / 2 - contentWidth / 2
        let offset = -CGFloat(self.position) * (contentWidth + spacing) + visibleOffset - 15
        return offset + self.translation
    }
    
    public func width(_ option: WidthOption) -> Self {
        var newSelf = self
        newSelf.contentWidthOption = option
        return newSelf
    }
    
    public func scrollAlpha(_ value: Double) -> Self {
        var newSelf = self
        newSelf.alphaFactor = value
        return newSelf
    }
    
    public func scrollScale(_ value: CGFloat) -> Self {
        var newSelf = self
        newSelf.sizeFactor = value
        return newSelf
    }
    
    public func edgeLeft(_ view: AnyView, width: WidthOption) -> Self {
        var newSelf = self
        newSelf.edgeLeftView = view
        newSelf.edgeLeftWidth = width
        return newSelf
    }
    
    public func edgeRight(_ view: AnyView, width: WidthOption) -> Self {
        var newSelf = self
        newSelf.edgeRightView = view
        newSelf.edgeRightWidth = width
        return newSelf
    }
    
    public func centerView(_ view: AnyView, width: WidthOption) -> Self {
        var newSelf = self
        newSelf.centerView = view
        newSelf.centerViewWidth = width
        return newSelf
    }
    
    public func onValueChanged(_ callback: @escaping (Item) -> Void) -> Self {
        var newSelf = self
        newSelf.onValueChanged = callback
        return newSelf
    }
    
    public func itemSpacing(_ value: CGFloat) -> Self {
        var newSelf = self
        newSelf.spacing = value
        return newSelf
    }
    
    private func drawContentView(_ position: Int, geometry: GeometryProxy) -> some View {
        var sizeResult: CGFloat = 1
        var alphaResult: Double = 1
        
        if sizeFactor != 1.0 || alphaFactor != 1.0 {
            let maxRange = floor(maxVisible(geometry) / 2.0)
            let offset = translation / self.calcContentWidth(geometry, option: contentWidthOption)
            let newIndex = CGFloat(self.position) - offset
            let posGap = CGFloat(position) - newIndex
            var per = abs(posGap / maxRange)
            if 1.0 < per {
                per = 1.0
            }
            
            if sizeFactor != 1.0 {
                let sizeGap = 1.0 - sizeFactor
                let preSizeRst = per * sizeGap
                sizeResult = 1 - preSizeRst
            }
            
            if alphaFactor != 1.0 {
                let alphaGap = 1.0 - alphaFactor
                let preAlphaRst = Double(per) * alphaGap
                alphaResult = 1.0 - preAlphaRst
            }
        }
        
        let item = items.wrappedValue[position]
        return contentBuilder(item)
            .scaleEffect(sizeResult)
            .opacity(alphaResult)
            .frame(width: self.calcContentWidth(geometry, option: contentWidthOption), alignment: .center)
            .onTapGesture {
                // Update position to the tapped item
                self.position = position
                self.onValueChanged?(item) // Trigger the value changed callback
                self.onTap(position)
            }
    }
    
    private func maxVisible(_ geometry: GeometryProxy) -> CGFloat {
        let visibleCount = geometry.size.width / self.calcContentWidth(geometry, option: contentWidthOption)
        return min(visibleCount, CGFloat(self.items.wrappedValue.count))
    }
    
    private func calcContentWidth(_ geometry: GeometryProxy, option: WidthOption) -> CGFloat {
        switch option {
        case .visibleCount(let count):
            return geometry.size.width / CGFloat(count)
        case .fixed(let width):
            return width
        case .ratio(let ratio):
            return geometry.size.width * ratio
        }
    }
}
