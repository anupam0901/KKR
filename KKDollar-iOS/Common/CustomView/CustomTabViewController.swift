//
//  CustomTabViewController.swift
//  KKDollar-iOS
//
//  Created by lyborey on 22/8/24.
//

import UIKit
import SwiftUI

struct CustomTabViewControllerWrapper: UIViewControllerRepresentable {
    @Binding var selectedIndex: Int
    var views: [AnyView]
    var onSwiping: ((Bool) -> Void)?
    
    func makeUIViewController(context: Context) -> CustomTabViewController {
        let customTabVC = CustomTabViewController()
        customTabVC.setSwiftUIViews(views)
        customTabVC.onPageChanged = { index in
            self.selectedIndex = index
        }
        customTabVC.onSwiping = onSwiping
        return customTabVC
    }
    
    func updateUIViewController(_ uiViewController: CustomTabViewController, context: Context) {
        // Update the UIViewController when SwiftUI state changes (if needed)
        if let currentIndex = uiViewController.viewControllers.firstIndex(of: uiViewController.pageViewController.viewControllers!.first!),
           currentIndex != selectedIndex {
            let direction: UIPageViewController.NavigationDirection = selectedIndex > currentIndex ? .forward : .reverse
            uiViewController.pageViewController.setViewControllers([uiViewController.viewControllers[selectedIndex]], direction: direction, animated: true, completion: nil)
        }
    }
}

class CustomTabViewController: UIViewController, UIPageViewControllerDelegate, UIPageViewControllerDataSource, UIScrollViewDelegate {
    var pageViewController: UIPageViewController!
    var viewControllers: [UIViewController] = []
    var onPageChanged: ((Int) -> Void)?
    var onSwiping: ((Bool) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor.clear
        setupPageViewController()
        
        // Set the initial page
        if let firstViewController = viewControllers.first {
            pageViewController.setViewControllers([firstViewController], direction: .forward, animated: true, completion: nil)
        }
    }
    
    private func setupPageViewController() {
        pageViewController = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal, options: nil)
        pageViewController.delegate = self
        pageViewController.dataSource = self
        
        addChild(pageViewController)
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParent: self)
        pageViewController.view.backgroundColor = UIColor.clear
        // Ensure the page view controller's view is sized correctly
        pageViewController.view.frame = view.bounds.inset(by: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0))
        
        for subview in pageViewController.view.subviews {
            if let scrollView = subview as? UIScrollView {
                scrollView.delegate = self
            }
        }
    }
    
    func setSwiftUIViews(_ views: [AnyView]) {
        viewControllers = views.map { view in
            let hostingController = UIHostingController(rootView: view)
            hostingController.view.backgroundColor = .clear // Set the background color to clear
            return hostingController
        }
    }
    
    // MARK: - UIPageViewControllerDataSource
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let currentIndex = viewControllers.firstIndex(of: viewController) else { return nil }
        let previousIndex = currentIndex - 1
        return previousIndex >= 0 ? viewControllers[previousIndex] : nil
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let currentIndex = viewControllers.firstIndex(of: viewController) else { return nil }
        let nextIndex = currentIndex + 1
        return nextIndex < viewControllers.count ? viewControllers[nextIndex] : nil
    }
    
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        if let visibleViewController = pageViewController.viewControllers?.first,
            let index = viewControllers.firstIndex(of: visibleViewController) {
            onPageChanged?(index)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageWidth = scrollView.frame.width
        let fractionalPage = scrollView.contentOffset.x / pageWidth
        if fractionalPage.truncatingRemainder(dividingBy: 1) != 0 {
            onSwiping?(true)
        } else {
            onSwiping?(false)
        }
    }
}
