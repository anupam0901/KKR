//
//  CustomLoaderView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/09/23.
//

import SwiftUI

class CustomLoaderUIView: UIView {
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        view.layer.cornerRadius = 10
        return view
    }()
    
    private let indicatorContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        view.layer.cornerRadius = 10
        return view
    }()
    
    private let indicatorView: UIActivityIndicatorView = {
        let view = UIActivityIndicatorView()
        view.startAnimating()
        view.style = .large
        view.color = .white
        return view
    }()
    
    init(message: String?) {
        super.init(frame: CGRect.zero)
        
        addSubview(containerView)
        containerView.addSubview(indicatorContainerView)
        indicatorContainerView.addSubview(indicatorView)
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        indicatorContainerView.translatesAutoresizingMaskIntoConstraints = false
        indicatorView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerView.widthAnchor.constraint(equalToConstant: UIScreen.screenWidth),
            containerView.heightAnchor.constraint(equalToConstant: UIScreen.screenHeight),
            
            indicatorContainerView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            indicatorContainerView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            indicatorContainerView.widthAnchor.constraint(equalToConstant: 100), // Adjust image size as needed
            indicatorContainerView.heightAnchor.constraint(equalToConstant: 100),
            
            indicatorView.widthAnchor.constraint(equalTo: indicatorContainerView.widthAnchor),
            indicatorView.heightAnchor.constraint(equalTo: indicatorContainerView.heightAnchor)
        ])
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class CustomLoader {
    class private func showLoader(message: String? = nil) {
        if let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
           let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
            let toastView = CustomLoaderUIView(message: message)
            toastView.frame = CGRect(x: 0, y: 0, width: window.frame.size.width, height: window.frame.size.height)
            window.addSubview(toastView)
        }
    }
    
    class func show(autoHide: Bool = false) {
        showLoader()
        if autoHide {
            DispatchQueue.main.asyncAfter(deadline: .now() + 30, execute: {
                hide()
            })
        }
    }
    
    class func hide() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first(where: { $0.isKeyWindow }) {
            for vi in window.subviews where ((vi as? CustomLoaderUIView) != nil) {
                vi.removeFromSuperview()
            }
        }
    }
}
