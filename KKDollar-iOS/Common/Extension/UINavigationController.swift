//
//  UINavigationController.swift
//  KKDollar-iOS
//
//  Created by Bhadresh on 18/10/23.
//

import Foundation
import UIKit
import SwiftUI

extension UINavigationController: UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if Configuration.isGameRoom {
            return false
        }
        return viewControllers.count > 1
    }

    // To make it works also with ScrollView
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }
}

extension View {
    func disableSwipeBack() -> some View {
        self.background(
            DisableSwipeBackView()
        )
    }
}

struct DisableSwipeBackView: UIViewControllerRepresentable {
    typealias UIViewControllerType = DisableSwipeBackViewController
    
    func makeUIViewController(context: Context) -> UIViewControllerType {
        UIViewControllerType()
    }
    
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {
    }
}

class DisableSwipeBackViewController: UIViewController {
    private var originalGestureRecognizer: UIGestureRecognizer?

    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        if let parent = parent?.parent,
           let navigationController = parent.navigationController,
           let interactivePopGestureRecognizer = navigationController.interactivePopGestureRecognizer {
            // Save the original gesture recognizer and remove it
            originalGestureRecognizer = interactivePopGestureRecognizer
            navigationController.view.removeGestureRecognizer(interactivePopGestureRecognizer)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // Restore the original gesture recognizer
        if let navigationController = self.navigationController,
           let gestureRecognizer = originalGestureRecognizer {
            navigationController.view.addGestureRecognizer(gestureRecognizer)
        }
    }
}
