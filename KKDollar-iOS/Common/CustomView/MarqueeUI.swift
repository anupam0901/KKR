//
//  MarqueeUI.swift
//  KKDollar-iOS
//
//  Created by lyborey on 6/11/23.
//

import UIKit
import SwiftUI

class LabelCollectionCell: UICollectionViewCell {
    // Custom cell implementation
    let label: UILabel = {
        let label = UILabel()
        label.font = UIFont(name: "Roboto-Regular", size: 12)
        label.textAlignment = .left
        label.textColor = UIColor.white
        label.backgroundColor = .clear
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(label)
        label.topAnchor.constraint(equalTo: contentView.topAnchor).isActive = true
        label.leftAnchor.constraint(equalTo: contentView.leftAnchor).isActive = true
        label.rightAnchor.constraint(equalTo: contentView.rightAnchor).isActive = true
        label.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

struct CollectionView: UIViewRepresentable {
    var marquee: [AnnouncementModel]
    var didSelectItem: ((Int) -> Void)?
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> UICollectionView {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = context.coordinator
        collectionView.dataSource = context.coordinator
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.isScrollEnabled = false
        collectionView.backgroundColor = UIColor.main
        collectionView.register(LabelCollectionCell.self, forCellWithReuseIdentifier: "LabelCollectionCell")
        context.coordinator.startMarquee(collectionView)
        return collectionView
    }
    
    func updateUIView(_ uiView: UICollectionView, context: Context) {
        // Implement update logic here
    }
    
    class Coordinator: NSObject, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
        var parent: CollectionView

        init(_ collectionView: CollectionView) {
            self.parent = collectionView
        }

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            parent.marquee.count
        }
        
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            parent.didSelectItem?(indexPath.row)
        }
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LabelCollectionCell", for: indexPath) as? LabelCollectionCell else {
                fatalError("Error")
            }
            cell.label.text = parent.marquee[indexPath.row].title
            return cell
        }
        
        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: textSize(text: parent.marquee[indexPath.row].title ?? "").width, height: collectionView.frame.height)
        }
        
        func textSize(text: String) -> CGSize {
            let size = text.sizeOf()
            return size
        }
        
        func startMarquee(_ collection: UICollectionView) {
                // You can implement the scrolling logic here using a timer, contentOffset adjustments, or other techniques
            DispatchQueue.main.asyncAfter(deadline: .now() + 1, execute: {
                let timer = Timer.scheduledTimer(timeInterval: 0.015, target: self, selector: #selector(self.performMarqueeScroll(_:)), userInfo: collection, repeats: true)
                RunLoop.current.add(timer, forMode: .common)
            })
        }

            // Method to perform the scrolling action
        @objc func performMarqueeScroll(_ timer: Timer) {
            guard let collection = timer.userInfo as? UICollectionView else { return }
                let contentOffset = collection.contentOffset.x + 1
                if contentOffset < collection.contentSize.width {
                    collection.contentOffset = CGPoint(x: contentOffset, y: 0)
                } else {
                    collection.contentOffset = CGPoint(x: -UIScreen.main.bounds.width, y: 0)
                }
            }
    }
    
}
