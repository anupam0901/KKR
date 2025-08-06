//
//  UISegmentedControl.swift
//  KKDollar-iOS
//
//  Created by Brilliant Dev on 29/7/24.
//

import Foundation
import UIKit

extension UISegmentedControl {
    override open func didMoveToSuperview() {
        super.didMoveToSuperview()
        self.setContentHuggingPriority(.defaultLow, for: .vertical)
    }
}
