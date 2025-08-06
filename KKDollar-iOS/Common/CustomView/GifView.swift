//
//  GifView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 28/8/23.
//

import SwiftUI
import FLAnimatedImage

struct GIFView: UIViewRepresentable {
    let animatedView = FLAnimatedImageView()
    var fileName: String
    var width: CGFloat = 70
    var height: CGFloat = 70
    func makeUIView(context: Context) -> UIView {
        
        let view = UIView()
        let path: String = Bundle.main.path(forResource: fileName, ofType: "gif")!
        let url = URL(fileURLWithPath: path)
        let gifData = try? Data(contentsOf: url)
        
        let gif = FLAnimatedImage(gifData: gifData)
        animatedView.animatedImage = gif
        animatedView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(animatedView)
        
        NSLayoutConstraint.activate([
            animatedView.heightAnchor.constraint(equalToConstant: width),
            animatedView.widthAnchor.constraint(equalToConstant: height),
            animatedView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            animatedView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        
    }
}
