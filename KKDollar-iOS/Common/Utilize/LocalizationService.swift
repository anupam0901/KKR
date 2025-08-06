//
//  LocalizationService.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 22/8/23.
//

import Foundation

class LocalizationService: ObservableObject {

    static let shared = LocalizationService()
    static let changedLanguage = Notification.Name("changedLanguage")
    private let selectedLanguage = "languageKey"
     var language: Language
    
     var defaults: UserDefaults {
        UserDefaults.standard
    }
    
    private init() {
        language = .english
    }
     func setLanguage(lang: Language) {
        if lang == language {
            return
        }
        defaults.set(language.rawValue, forKey: selectedLanguage)
        defaults.set([language.rawValue], forKey: "AppleLanguages")
        defaults.synchronize()
        language = lang
        NotificationCenter.default.post(name: UserPreference.changedLanguage, object: nil)
    }
    
     func getLanguage() -> Language {
        guard let languageCode = UserDefaults.standard.string(forKey: selectedLanguage) else {
            return userLanguage()
        }
        if let lang = Language(rawValue: languageCode) {
            language = lang
        } else {
            language = userLanguage()
        }
        return language
    }
    
     func userLanguage() -> Language {
            if let lang = Locale.preferredLanguages.first {
                if lang.hasPrefix("zh-Hans") {
                    return .chinese
                } else if lang.hasPrefix("km-KH") {
                    return .khmer
                } else if lang.hasPrefix("ms") {
                    return .malay
                } else if lang.hasPrefix("th") {
                    return .thai
                } else {
                    return .english
                }
            }
        return .english
    }
    
//    private func getLanguagesPlistArray() -> [LanguageModel] {
//
//        var propertyListFormat =  PropertyListSerialization.PropertyListFormat.xml //Format of the Property List.
//             var plistData: [[String: AnyObject]] = [[:]] //Our data
//             let plistPath: String? = Bundle.main.path(forResource: "languages", ofType: "plist")! //the path of the data
//             let plistXML = FileManager.default.contents(atPath: plistPath!)!
//             do {//convert the data to a dictionary and handle errors.
//     plistData = try PropertyListSerialization.propertyList(from: plistXML, options: .mutableContainersAndLeaves, format: &propertyListFormat) as! [[String:AnyObject]]
//
//             } catch {
//                 print("Error reading plist: \(error), format: \(propertyListFormat)")
//             }
//        var langArray = [LanguageModel]()
//        for dict in plistData {
//            let imgCode = dict["imgCode"] as! Int
//            let code = dict["code"] as! String
//            let iconName = dict["iconName"] as! String
//            let title = dict["title"] as! String
//            let serverCode = dict["serverCode"] as! String
//            let lang = LanguageModel(imgCode: imgCode, code: code, iconName: iconName, title: title, serverCode: serverCode)
//            langArray.append(lang)
//        }
//
//        return langArray
//    }
//
//    private func getSelectedLanguage(code: String) -> LanguageModel  {
//       let languageArr = getLanguagesPlistArray()
//        for  lang in languageArr {
//            if lang.code == code   {
//                if code.hasPrefix(code) {
//                    return lang
//                }
//            }
//        }
//        return LanguageModel(imgCode: 2, code: "en", iconName: "home_language_en", title: "English", serverCode: "en_US")
//    }
}

enum Language: String {
    case chinese = "zh-Hans"
    case english = "en"
    case khmer = "km-KH"
    case malay = "ms"
    case thai = "th"
}

struct LanguageModel {
    let imgCode: Int
    let code: String
    let iconName: String
    let title: String
    let serverCode: String
}

extension String {
    func localized(_ language: Language) -> String {
        let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj")
        let bundle: Bundle
        if let path = path {
            bundle = Bundle(path: path) ?? .main
        } else {
            bundle = .main
        }
        let translatedText = bundle.localizedString(forKey: self, value: "", table: nil)
        return translatedText
    }
}
