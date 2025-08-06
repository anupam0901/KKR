//
//  UIApplication.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 01/07/25.
//

extension UIApplication {
    /// Returns the safe area top inset of the key window. Must be called on the main thread.
    static var safeAreaTopInset: CGFloat {
        assert(Thread.isMainThread, "UIApplication.safeAreaTopInset must be accessed on the main thread!")
        guard let keyWindow = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow }) else {
            return 0
        }
        return keyWindow.safeAreaInsets.top
    }

    /// Returns recommended status bar padding (20 or 40). Must be called on the main thread.
    static var statusBarPadding: CGFloat {
        assert(Thread.isMainThread, "UIApplication.statusBarPadding must be accessed on the main thread!")
        guard let keyWindow = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow }) else {
            return 20
        }
        let topInset = keyWindow.safeAreaInsets.top
        return topInset >= 44 ? 40 : 20 // iPhone X+ "notch" vs. classic status bar
    }
}
