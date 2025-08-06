//
//  SystemMaintenceView.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 07/09/23.
//

import UIKit
import SwiftUI

class SystemMaintenceView: UIView {
    // Properties
    private let backButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "back")?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.tintColor = UIColor.white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.boldSystemFont(ofSize: 20)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    private let centerTextLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0 // Allow multiple lines
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let centerDetailsLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 0 // Allow multiple lines
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupViews()
    }
    
    private func setupViews() {
        // Add background image view
        addSubview(backgroundImageView)

        NSLayoutConstraint.activate([
            backgroundImageView.centerYAnchor.constraint(equalTo: self.centerYAnchor, constant: -200),
            backgroundImageView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            backgroundImageView.widthAnchor.constraint(equalTo: self.widthAnchor, constant: -100),
            backgroundImageView.heightAnchor.constraint(equalTo: self.widthAnchor, constant: -100)
        ])
        self.backgroundColor = UIColor(Color.commonBg2)

        // Add back button
        addSubview(backButton)
        backButton.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 16).isActive = true
        backButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16).isActive = true
        backButton.addTarget(self, action: #selector(didTapBackButton), for: .touchUpInside)

        // Add title label
        addSubview(titleLabel)
        titleLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 10).isActive = true
        titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        
        // Add center text label
        addSubview(centerTextLabel)
        centerTextLabel.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        centerTextLabel.centerYAnchor.constraint(equalTo: centerYAnchor).isActive = true
        
        // Add center details label
        addSubview(centerDetailsLabel)
        centerDetailsLabel.centerXAnchor.constraint(equalTo: centerXAnchor).isActive = true
        centerDetailsLabel.topAnchor.constraint(equalTo: centerTextLabel.bottomAnchor, constant: 10).isActive = true
        
        // Set data
        titleLabel.text = "system_maintenance".localizable
        titleLabel.font = .boldSystemFont(ofSize: 18)
        
        centerTextLabel.text = "system_is_under_maintenance".localizable
        centerTextLabel.font = .boldSystemFont(ofSize: 14)

        centerDetailsLabel.text = "Center Details\nMultiline\nLabel"
        centerDetailsLabel.font = .boldSystemFont(ofSize: 14)

        backgroundImageView.image = UIImage(named: "maintenance_icon") // Set your image name here

    }
    
    @objc func didTapBackButton() {
        UIView.animate(withDuration: 0.5, animations: {
            self.alpha = 0.0
        }, completion: { _ in
            // Exit the app
            UIControl().sendAction(#selector(NSXPCConnection.suspend), to: UIApplication.shared, for: nil)
            exit(0)
        })
    }
    
    func setupDataForStartData(startDate: String?, endDate: String?) {
        if let sDate = startDate, let eDate = endDate {
            centerDetailsLabel.text = "\(sDate) - \(eDate)"
        }
    }
}
