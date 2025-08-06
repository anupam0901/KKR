//
//  Font.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/4/24.
//

import SwiftUI

extension Font {
    static func roboto(size: CGFloat) -> Font {
        return Font.custom("Roboto-Regular", size: size)
    }
    
    static func robotoMedium(size: CGFloat) -> Font {
        return Font.custom("Roboto-Medium", size: size)
    }
    
    static func robotoBold(size: CGFloat) -> Font {
        return Font.custom("Roboto-Bold", size: size)
    }
    
    static func robotoBlack(size: CGFloat) -> Font {
        return Font.custom("Roboto-Black", size: size)
    }
    
    static func interBlack(size: CGFloat) -> Font {
        return Font.custom("Inter_24pt-Black", size: size)
    } 
    
    static func interExtraBold(size: CGFloat) -> Font {
        return Font.custom("Inter-ExtraBold", size: size)
    }
    
    static func interBold(size: CGFloat) -> Font {
        return Font.custom("Inter-Bold", size: size)
    }
    
    static func interSemiBold(size: CGFloat) -> Font {
        return Font.custom("Inter-SemiBold", size: size)
    } 
    
    static func interMedium(size: CGFloat) -> Font {
        return Font.custom("Inter-Medium", size: size)
    }
    
    static func interRegular(size: CGFloat) -> Font {
        return Font.custom("Inter-Regular", size: size)
    }
}
