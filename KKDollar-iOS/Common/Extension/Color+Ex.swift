//
//  Color+Ec.swift
//  KKDollar-iOS
//
//  Created by lyborey on 11/8/23.
//

import SwiftUI

// This Color code we can remove by user direct calling but we have to enable Generate Swift asset
extension UIColor {
//    static var main: UIColor {
//        return UIColor(named: "Main")!
//    }
//    
//    static var commonText: UIColor {
//        return UIColor(named: "CommonText")!
//    }
//    
//    static var textFieldError: UIColor {
//        return UIColor(named: "TextFieldError")!
//    }
//    
//    static var textFieldBorder: UIColor {
//        return UIColor(named: "TextFieldBorder")!
//    }
//    
//    static var commonBg: UIColor {
//        return UIColor(named: "commonBg")!
//    }
//    static var homeText: UIColor {
//        return  UIColor(named: "homeText")!
//    }
}

extension Color {
    // Common
//    static let main = Color("Main")
//    static let commonText = Color("CommonText")
//    static let commonGray = Color("CommonGray")
//    static let viewBackground = Color("ViewBackground")
//    static let categoryTitle = Color("CategoryTitle")
//    static let textFieldBorder = Color("TextFieldBorder")
//    static let textFieldLabel = Color("TextFieldLabel")
    
    // MARK: Home
//    static let tabBarItem = Color("TabBarItem")
//    static let gameTitle = Color("GameTitle")
//    static let qualityServiceBg = Color("QualityServiceBg")
//    static let qualityServiceBorder = Color("QualityServiceBorder")
//    static let announcementBG = Color("AnnouncementBG")
//    static let announcementBorder = Color("AnnouncementBorder")
//    static let deliverySpeedCardBG = Color("DeliverySpeedCardBG")
//    static let deliverySpeedSubtitle = Color("DeliverySpeedSubtitle")
//    static let serviceSubtitle = Color("ServiceSubtitle")
    
    // MARK: Gradient
    static let mainLinearGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color(hex: "30D9FE"), location: 0),
            Gradient.Stop(color: Color(hex: "2474FE"), location: 1)
        ],
        startPoint: UnitPoint(x: 0, y: 0), endPoint: UnitPoint(x: 1, y: 1))
    
    static let gameCardGradient = RadialGradient(
        gradient: Gradient(colors: [Color(hex: "0D4262"), Color(hex: "0D0B21")]),
        center: .center, startRadius: 1, endRadius: 70)
    
    static let pickerViewGradient = LinearGradient(gradient: Gradient(colors: [
        Color(hex: "FE370A").opacity(0.0),
        Color(hex: "FE370A").opacity(0.40),
        Color(hex: "FE370A").opacity(0.40),
        Color(hex: "FE370A").opacity(0.0)]), startPoint: .leading, endPoint: .trailing)
    
    static let vipLinearGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color(hex: "454545"), location: 0),
            Gradient.Stop(color: Color(hex: "1E1E1E"), location: 1)
        ],
        startPoint: UnitPoint(x: 0.5, y: 0), endPoint: UnitPoint(x: 0.5, y: 1))
    
    static let goldLinearGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color(hex: "FFE7BC"), location: 0),
            Gradient.Stop(color: Color(hex: "F7C674"), location: 0.5),
            Gradient.Stop(color: Color(hex: "FFE7BC"), location: 1)
        ],
        startPoint: UnitPoint(x: 0.5, y: 0), endPoint: UnitPoint(x: 0.5, y: 1))
    
    static let spinListLinearGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color(hex: "691300"), location: 0),
            Gradient.Stop(color: Color(hex: "901B00"), location: 1)
        ],
        startPoint: UnitPoint(x: 0.5, y: 0), endPoint: UnitPoint(x: 0.5, y: 1))   
    
    static let agentCardItemLinearGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color(hex: "313A60"), location: 0),
            Gradient.Stop(color: Color(hex: "131724"), location: 1)
        ],
        startPoint: UnitPoint(x: 0.5, y: 0), endPoint: UnitPoint(x: 0.5, y: 1)) 
    static let mainGradient =  LinearGradient(
        stops: [
            Gradient.Stop(color: Color.main, location: 0),
            Gradient.Stop(color: Color.main, location: 1)
        ],
        startPoint: UnitPoint(x: 0.5, y: 0), endPoint: UnitPoint(x: 0.5, y: 1))
    
    static let goldSpinWalletBalance =   LinearGradient(stops: [
        .init(color: Color(hex: "E9D7B3"), location: 0),
        .init(color: Color(hex: "B39364"), location: 1)
    ], startPoint: .top, endPoint: .bottom)
    
    static let paidSpinBtn =   LinearGradient(stops: [
        .init(color: Color(hex: "FF9B01"), location: 0),
        .init(color: Color(hex: "FF2D00"), location: 1)
    ], startPoint: .top, endPoint: .bottom)  
    
    static let winCardAmt =   LinearGradient(stops: [
        .init(color: Color(hex: "F8351B"), location: 0),
        .init(color: Color(hex: "DE202B"), location: 1)
    ], startPoint: .top, endPoint: .bottom)
    
    // MARK: Member
//    static let memberPanelBg = Color("MemberPanelBg")
//    static let memberSectionTitle = Color("MemberSectionTitle")
//    static let panelDivider = Color("PanelDivider")

    // MARK: From here is the old color
//    static let testColor = Color("TestColor")
//
//    // Header
//    static let headerNavBar = Color("HeaderNavBar")
//    static let headerColor = Color("headerColor")
//    
//    // Agency
//    static let agencyOpenaccountTitle = Color("agencyOpenaccountTitle")
//    static let agencyReportTitle = Color("agencyReportTitle")
//    static let agencyOpenAccount = Color("agencyOpenaccount")
//    static let agencyReportContent = Color("agencyReportContent")
//    static let agencyDecLine = Color("agencyDecLine")
//    static let agencyLightBlue = Color("agencyLightBlue")
//    static let firstAgentPerform = Color("firstAgentPerform")
//    static let secondAgentPerform = Color("secondAgentPerform")
//    
//    // UserInfo
//    static let userInfoMessageText = Color("userInfoMessageText")
//    static let userInfoVIPText = Color("userInfoVIPText")
//    static let userInfoVIPProcessBg = Color("userInfoVIPProcessBg")
//    static let userInfoUsername = Color("userInfoUsername")
//    static let userInfoMoneySearchBtn = Color("userInfoMoneySearchBtn")
//    static let userInfoMoneySearchZhangbian = Color("userInfoMoneySearchZhangbian")
//    
//    // Recharge
//    static let rechargeRechargeTitle = Color("rechargeRechargeTitle")
//    
//    // TabBar
//    static let tabBarBg = Color("tabBarBg")
//    static let tabBarItemH = Color("tabBarItemH")
//    
//    // Status
//    static let statusBarDefault = Color("statusBarDefault")
//    
//    // Home
//    static let homeCellBg = Color("homeCellBg")
//    static let homeFontColor = Color("homeFontColor")
//    static let homeLineShu = Color("homeLineShu")
//    static let homeMarqueeBg = Color("homeMarqueeBg")
//    static let homeText = Color("homeText")
//    static let homeTextS = Color("homeTextS")
//    static let homeAdBg1 = Color("homeAdBg1")
//    static let homeAdTitle = Color("homeAdTitle")
//    static let homeAdTitle2 = Color("homeAdTitle2")
//    static let homeAdBg2 = Color("homeAdBg2")
//    static let textBlackColor = Color("textBlackColor")
//    
//    // Chip
//    static let chipMy = Color("chipMy")
//    static let chipMyChip = Color("chipMyChip")
//    static let chipRecordCellBg = Color("chipRecordCellBg")
//    static let chipRecordCellLine = Color("chipRecordCellLine")
//    static let chipRecordTitleBg = Color("chipRecordTitleBg")
//    
//    // Common
//    static let commonText1 = Color("commonText1")
//    static let commonText2 = Color("commonText2")
//    static let commonText3 = Color("commonText3")
//    static let commonBg = Color("commonBg")
//    static let commonBg2 = Color("commonBg2")
//    static let divider = Color("divider")
//    static let commonLightGray = Color("commonLightGray")
//    static let commonBlueColor = Color("commonBlueColor")
//    static let commonGreenColor = Color("commonGreenColor")
//    static let commonRedColor = Color("commonRedColor")
//    static let commonLightBrownColor = Color("commonLightBrownColor")
//    static let commonGrayColorOld = Color("commonGrayColorOld")
//    static let commonOrangeColor = Color("commonOrangeColor")
//    static let commonDarkGray = Color("commonDarkGray")
//    static let commonLightBlue = Color("commonLightBlue")
//    static let commonGameColor = Color("commonGameColor")
//    static let commonDarkOrange = Color("commonDarkOrange")
//    static let commonLightOrange = Color("commonLightOrange")
//    static let mainlyBlueColor = Color("mainlyBlueColor")
//    
//    // Rolling
//    static let rollingRectangle = Color("rollingRectangle")
//    static let rollingHeadTextColor = Color("rollingHeadTextColor")
//    static let rollingTextColor = Color("rollingTextColor")
//    
//    //  withdraw
//    static let eligibleViewColor = Color("eligibleViewColor")
//    static let withDrawBlueColor = Color("withDrawBlueColor")
//    static let withdrawBrownColor = Color("withdrawBrownColor")
//    static let withdrawDarkBlueColor = Color("withdrawDarkBlueColor")
//    static let firstLinearGradientColor = Color("firstLinearGradientColor")
//    static let secondLinearGradientColor = Color("secondLinearGradientColor")
//    static let rechargeBgColor = Color("rechargeBgColor")
//    static let viewBorderColor = Color("viewBorderColor")
//    
//    // Balance summary
//    static let firstBalanceColor = Color("firstBalanceColor")
//    static let secondBalanceColor = Color("secondBalanceColor")
//    
//    // Settings
//    static let settingSubtitleColor = Color("settingSubtitleColor")
//    
//    // My Wallet
//    static let myWalletLightGray = Color("myWalletLightGray")
//    
//    // Turn Over
//    static let turnOverBlue = Color("turnOverBlue")
//    static let firstTurnOver = Color("firstTurnOver")
//    static let secondTurnOver = Color("secondTurnOver")
//    
//    // VIP
//    static let vpiLightBlue = Color("vpiLightBlue")
//    static let vipWhiteBlue = Color("vipWhiteBlue")
//    static let vipWhiteGreen = Color("vipWhiteGreen")
//    static let vipThinBlue = Color("vipThinBlue")
//    static let vipHeadColor = Color("vipHeadColor")
//    static let vipLightColor = Color("vipLightColor")
//    
//    // Deposit history
//    static let depositBlueColor = Color("depositBlueColor")
//    static let firstDepositColor = Color("firstDepositColor")
//    static let secondDepositColor = Color("secondDepositColor")
//    static let depositDarkGreen = Color("depositDarkGreen")
//    
//    // Pagination
//    static let arrowBtnBg = Color("arrowBtnBg")
//    static let doubleArrowBtn = Color("doubleArrowBtn")
//    static let pageBtnBg = Color("pageBtnBg")
//    static let selectPageBtnBg = Color("selectPageBtnBg")
//    static let pageBtn = Color("pageBtn")
    
    // Re Design colors as per new Figma
    static let primaryBackgroundColor = Color("backgroundColor")
    static let secondaryBackgroundColor = Color.white
    static let backButonColor = Color.black
    static let primaryTextColor = Color.black
    static let secondaryTextColor = Color.black
    static let primaryThemeColor = Color.main
    static let secondoryThemeColor = Color.blue.opacity(0.5)
    static let placeHolderColor = Color.gray

}

extension Color {
    init(hex: String) {
        var hexSanitized = hex
        if hexSanitized.hasPrefix("#") {
            hexSanitized.removeFirst()
        }
        let scanner = Scanner(string: hexSanitized)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        
        let r = (rgbValue & 0xff0000) >> 16
        let g = (rgbValue & 0xff00) >> 8
        let b = rgbValue & 0xff
        
        self.init(
            red: CGFloat(r) / 0xff,
            green: CGFloat(g) / 0xff,
            blue: CGFloat(b) / 0xff
        )
    }
    static func random(randomOpacity: Bool = false) -> Color {
        Color(
            red: .random(in: 0...1),
            green: .random(in: 0...1),
            blue: .random(in: 0...1),
            opacity: randomOpacity ? .random(in: 0...1) : 1
        )
    }
}

extension UIColor {
    convenience init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = (rgbValue & 0xff0000) >> 16
        let g = (rgbValue & 0xff00) >> 8
        let b = rgbValue & 0xff
        self.init(
            red: CGFloat(r) / 0xff,
            green: CGFloat(g) / 0xff,
            blue: CGFloat(b) / 0xff, alpha: 1
        )
    }
}

extension UIColor {
    // Helper method to check if color is approximately black
    var isApproximatelyBlack: Bool {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        if getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            return red < 0.1 && green < 0.1 && blue < 0.1
        }
        return false
    }
    
    // Helper method to check if color is approximately white
    var isApproximatelyWhite: Bool {
        var white: CGFloat = 0
        var alpha: CGFloat = 0
        if getWhite(&white, alpha: &alpha) {
            return white > 0.9
        }
        return false
    }
    
    static var roadMapBgColor: UIColor {
        return .clear
    }
    static var tieColor: UIColor {
     //   return UIColor.init(hex: "6DD400")
        return UIColor.init(hex: "018700")
        
    }
}
