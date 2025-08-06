//
//  AnnoucementView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 24/5/24.
//

import SwiftUI
import SwiftUIIntrospect

struct AnnoucementView: View {
   @Binding var annouceumentList: [AnnouncementModel]?
    @State private var number: Int = 0
    @State private var timer: Timer?
    @State private var isScrolling: Bool = false
    @State private var dragOffset: CGFloat = .zero
    @State private var infiniteData: [AnnouncementModel] = []
    var action: (AnnouncementModel) -> Void
    
    var body: some View {
        Group {
            HStack(spacing: 0) {
                Image(.newAnnouncement)
                    .frame(width: 20, height: 20)
                    .padding([.leading, .trailing], 5)
                if let announcement = annouceumentList, !announcement.isEmpty {
                    ZStack {
//                        NavigationLink("",
//                                       destination: MessageDetailView(announeInfo: announcement[self.indexMarquee]),
//                                       isActive: $isPushMarquee).hidden()
                        CollectionView(marquee: announcement) { index in
                            var selectedAnounce = announcement[index]
                            if let content = announcement[index].content?.htmlToAttributedString(isDarkMode: UserPreference.shared.getIsDarkMode()) {
                                let mutableAttributedString = NSMutableAttributedString(attributedString: content)
                                selectedAnounce.contentAttr = AttributedString(mutableAttributedString)
                            }
                            action(selectedAnounce)
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(height: 35)
            .background(Color.main)
            .cornerRadius(Dimens.cornerRadius)
            .padding(.horizontal, 16)
        }
    }
}

struct InfiniteScrollView: View {
    @State private var currentIndex = 0
    @Binding var number: Int
    var infiniteData: [AnnouncementModel]  // Replace with your actual data model

    private let scrollInterval = 5.0  // Interval for auto-scroll in seconds
    private let itemHeight: CGFloat = 40  // Fixed height for each item
    private let animationDuration = 0.3  // Duration for each scroll animation

    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        ForEach(0..<infiniteData.count, id: \.self) { i in
                            HStack {
                                Text(infiniteData[i].title ?? "")
                                    .foregroundColor(.white)
                                    .font(.system(size: 12))
                                    .frame(height: itemHeight)
                                Spacer()
                            }
                        }
                    }
                    .frame(width: geometry.size.width)
                    .onAppear {
                        startAutoScroll(proxy: proxy)
                    }
                }
                .padding(.vertical, 2.5)
            }
        }
    }

    private func startAutoScroll(proxy: ScrollViewProxy) {
        guard !infiniteData.isEmpty else { return }

        Timer.scheduledTimer(withTimeInterval: scrollInterval, repeats: true) { _ in
            withAnimation(.easeInOut(duration: animationDuration)) {
                // Increment and reset if needed
                currentIndex = (currentIndex + 1) % infiniteData.count
                proxy.scrollTo(currentIndex, anchor: .center)
                
                // Update the binding to keep track of the selection
                number = currentIndex
            }
        }
    }
}
