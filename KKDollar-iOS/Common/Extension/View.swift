//
//  UIView.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 9/8/23.
//

import Foundation
import SwiftUI

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape( RoundedCorner(radius: radius, corners: corners) )
    }
    
    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundColor(color))
    }
    
    func placeholder<Content: View>(
            when shouldShow: Bool,
            alignment: Alignment = .leading,
            @ViewBuilder placeholder: () -> Content) -> some View {

            ZStack(alignment: alignment) {
                placeholder().opacity(shouldShow ? 1 : 0)
                self
            }
        }
    
    func limitInputLength(value: Binding<String>, length: Int) -> some View {
        self.modifier(TextFieldLimitModifer(value: value, length: length))
    }
    
    func customSheet<Content>(isPresented: Binding<Bool>, height: CGFloat = 250, isCenter: Bool = false, isForTg: Bool = false, isDarkMode: Bool = false,
                              onDismiss: @escaping () -> Void,
                              @ViewBuilder content: @escaping () -> Content) -> some View where Content: View {
//        if #available(iOS 18.0, *) {
//            return self.sheet(isPresented: isPresented) {
//                content()
//                    .presentationDetents([.height(height)])
//            }
//        } else {
            return self.fullScreenCover(isPresented: isPresented, onDismiss: onDismiss) {
                ZStack {
                    Color.black.opacity(0.01)
                        .ignoresSafeArea(edges: .top)
                        .onTapGesture(perform: onDismiss)
                    VStack {
                        Spacer()
                        if isCenter {
                            content()
                        } else {
                            content()
                                .frame(height: height)
                                .background(Color.commonBg.ignoresSafeArea())
                                .cornerRadius(isForTg ? 25 : Dimens.largeCornerRadius, corners: [.topLeft, .topRight])
                                .shadow(color: isForTg ? (isDarkMode ? .clear : .gray.opacity(0.5)) : .clear, radius: 3, x: 0, y: -3)
                        }
                        if isCenter {
                            Spacer()
                        }
                    }
                }
                .background(TransparentView())
            }
//        }
    }
    
    func toolbarEvelation() -> some View {
        self.frame(height: 45)
            .frame(maxWidth: .infinity)
        .background(
            Color.headerNavBar
                .ignoresSafeArea()
                .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        )
    }
}

struct RoundedCorner: Shape {

    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat
    var edges: [Edge]

    func path(in rect: CGRect) -> Path {
        edges.map { edge -> Path in
            switch edge {
            case .top: return Path(.init(x: rect.minX, y: rect.minY, width: rect.width, height: width))
            case .bottom: return Path(.init(x: rect.minX, y: rect.maxY - width, width: rect.width, height: width))
            case .leading: return Path(.init(x: rect.minX, y: rect.minY, width: width, height: rect.height))
            case .trailing: return Path(.init(x: rect.maxX - width, y: rect.minY, width: width, height: rect.height))
            }
        }.reduce(into: Path()) { $0.addPath($1) }
    }
}

struct TextFieldLimitModifer: ViewModifier {
    @Binding var value: String
    var length: Int

    func body(content: Content) -> some View {
        content
            .onReceive(value.publisher.collect()) {
                value = String($0.prefix(length))
            }
    }
}

extension View {
    func scrollToOffset(contentOffset: Binding<CGPoint?>) -> some View {
        return self.background {
            InternalScrollViewHelper(contentOffset: contentOffset)
        }
    }
}

struct InternalScrollViewHelper: UIViewRepresentable {
    @Binding var contentOffset: CGPoint?
    @State private var scrollView: UIScrollView?

    func makeUIView(context: Context) -> some UIView {
        let view = ScrollViewIdentifier()
        view.scrollViewCompletion = { scrollView in
            self.scrollView = scrollView
        }
        return view
    }

    func updateUIView(_ uiView: UIViewType, context: Context) {
        if let contentOffset {
            scrollView?.setContentOffset(contentOffset, animated: true)
        }
    }
}

final class ScrollViewIdentifier: UIView {
    var scrollViewCompletion: ((UIScrollView) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
    }

    override func didMoveToWindow() {
        guard let scrollView = superview?.superview?.superview as? UIScrollView else {
            return
        }
        self.scrollViewCompletion?(scrollView)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}
