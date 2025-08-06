//
//  CustomToastUIView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 06/09/23.
//

import UIKit

class CustomToastUIView: UIView {
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        view.layer.cornerRadius = 10
        return view
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.tintColor = .white
        return imageView
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.textAlignment = .center
        label.font = UIFont.boldSystemFont(ofSize: 18)
        return label
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = UIFont.boldSystemFont(ofSize: 16)
        return label
    }()
    
    init(title: String? = nil, message: String, imageName: String? = nil) {
        super.init(frame: CGRect.zero)
        
        addSubview(containerView)
        
        if let imageName = imageName, let image = UIImage(named: imageName) {
            imageView.image = image
            containerView.addSubview(imageView)
        }
        
        titleLabel.text = title
        containerView.addSubview(titleLabel)
        
        messageLabel.text = message
        containerView.addSubview(messageLabel)
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        imageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: centerYAnchor),
            containerView.widthAnchor.constraint(lessThanOrEqualToConstant: UIScreen.screenWidth * 0.9),
            
            imageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            imageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 40), // Adjust image size as needed
            imageView.heightAnchor.constraint(equalToConstant: 40),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            
            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 5),
            messageLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            messageLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -15)
        ])
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class Toast {
    private class func showAlert(title: String?, message: String, imageName: String) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first(where: { $0.isKeyWindow }) else { return }

        let displayDuration: Double = 1.5
        let fadeDuration: Double = 0.3

        window.isUserInteractionEnabled = false

        let toastView = CustomToastUIView(title: title, message: message, imageName: imageName)
        let toastWidth = window.frame.width - 120
        toastView.frame = CGRect(x: 60, y: UIScreen.main.bounds.height * 0.45, width: toastWidth, height: 50) // <-- Set fixed height

        toastView.alpha = 0
        window.addSubview(toastView)

        // Fade in
        UIView.animate(withDuration: fadeDuration, animations: {
            toastView.alpha = 1
        }) { _ in
            // Wait, then fade out
            UIView.animate(withDuration: fadeDuration, delay: displayDuration, options: [], animations: {
                toastView.alpha = 0
            }) { _ in
                window.isUserInteractionEnabled = true
                toastView.removeFromSuperview()
            }
        }
    }

    class func showPositiveMessage(title: String? = nil, message: String) {
        showAlert(title: title, message: message, imageName: "icSucess")
    }

    class func showNegativeMessage(title: String? = nil, message: String) {
        showAlert(title: title, message: message, imageName: "icErrorAlert")
    }
}
