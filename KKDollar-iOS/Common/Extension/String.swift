//
//  String.swift
//  KKDollar-iOS
//
//  Created by Chhan Sophearith on 8/8/23.
//

import Foundation
import SwiftUI

extension String {
    
//    var localizable: String {
//        let langCode = Configuration.userLanguage()
//        return localized(code: langCode)
//    }
    var localizable: String {
        if let text = keyTranslations?[self] {
            return text
        }
        return self.replacingOccurrences(of: "mobile_", with: "").replacingOccurrences(of: "_", with: " ").capitalized
    }
    
    private func localized(code: String = "zh-Hans") -> String {
        guard let bundlePath = Bundle.main.path(forResource: code, ofType: "lproj") else {
            return self
        }
        let languageBundle = Bundle(path: bundlePath)
        guard let translatedText = languageBundle?.localizedString(forKey: self, value: "", table: nil) else {
            return ""
        }
        return translatedText
    }
    
     func separated(by separator: String = "  ", stride: Int = 4) -> String {
        return enumerated().map { $0.isMultiple(of: stride) && ($0 != 0) ? "\(separator)\($1)" : String($1) }.joined()
    }
    
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"

        let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self)
    }
    
    func replace(target: String, withString: String) -> String {
        return self.replacingOccurrences(of: target, with: withString, options: NSString.CompareOptions.literal, range: nil)
    }
    
    func sizeOf() -> CGSize {
        let font = UIFont(name: "Inter-Regular", size: 13)
        return self.size(withAttributes: [NSAttributedString.Key.font: font as Any])
    }
    
//    var htmlToAttributedString: NSAttributedString? {
//        guard let data = data(using: .utf8) else { return nil }
//        do {
//            return try NSAttributedString(data: data,
//                                          options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue],
//                                          documentAttributes: nil)
//        } catch {
//            return nil
//        }
//    }
//    var htmlToAttributedString: NSAttributedString? {
//        let trimmedHTML = self.trimmingCharacters(in: .whitespacesAndNewlines)
//
//        let htmlWithCSS = """
//               <style>
//               body { line-height: 10.8; }
//               p { margin: 100px 0; line-height: 11.8; } /* Adjust line height and margin as needed */
//               </style>
//               <p>\(trimmedHTML)</p>
//               """
//        guard let data = htmlWithCSS.data(using: .utf8) else { return nil }
//        do {
//            let attributedString = try NSMutableAttributedString(
//                data: data,
//                options: [
//                    .documentType: NSAttributedString.DocumentType.html,
//                    .characterEncoding: String.Encoding.utf8.rawValue
//                ],
//                documentAttributes: nil
//            )
//            
//            // Adjusts font size based on device settings
//            attributedString.enumerateAttribute(.font, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
//                if let font = value as? UIFont {
//                    let scaledFont = UIFontMetrics.default.scaledFont(for: font)
//                    attributedString.addAttribute(.font, value: scaledFont, range: range)
//                }
//            }
//            
//            // Adjusts color for dark mode
//            attributedString.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
//                if let color = value as? UIColor {
//                    // Check if color is approximately black or white
//                    if color.isApproximatelyBlack || color.isApproximatelyWhite {
//                        let adjustedColor: UIColor = UITraitCollection.current.userInterfaceStyle == .dark ? .white : .black
//                        attributedString.addAttribute(.foregroundColor, value: adjustedColor, range: range)
//                    }
//                } else {
//                    // Set default color if no color is found (optional)
//                    let defaultColor: UIColor = UITraitCollection.current.userInterfaceStyle == .dark ? .white : .black
//                    attributedString.addAttribute(.foregroundColor, value: defaultColor, range: range)
//                }
//            }
//            // Apply paragraph style for line spacing
//            let paragraphStyle = NSMutableParagraphStyle()
//            paragraphStyle.lineSpacing = 8
//            paragraphStyle.paragraphSpacing = 10
//            attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: attributedString.length))
//            
//            return attributedString
//        } catch {
//            print("Error converting HTML to attributed string: \(error)")
//            return nil
//        }
//    }
    /// Removes empty rows, cells, and unwanted HTML content.
     func sanitizeHTML() -> String {
         return self
             .replacingOccurrences(of: "<tr>(<td.*?><\\/td>)+<\\/tr>", with: "", options: .regularExpression)
             .replacingOccurrences(of: "<br>", with: "", options: .regularExpression)
     }
    
    func htmlToAttributedString(isDarkMode: Bool = true, defaultFontSize: CGFloat = 14) -> NSAttributedString? {
        let trimmedHTML = self.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Remove empty table rows
        let sanitizedHTML = trimmedHTML
            .replacingOccurrences(of: #"<tr>\s*<td[^>]*>\s*</td>(\s*<td[^>]*>\s*</td>)*\s*</tr>"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"<(p|br|div)>\s*</\1>"#, with: "", options: .regularExpression) // Remove empty tags
            .replacingOccurrences(of: #"style="[^"]*""#, with: "", options: .regularExpression) // Remove inline styles
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Set text color and background color based on dark mode
        let textColor = isDarkMode ? "#FFFFFF" : "#000000"
        let backgroundColor = isDarkMode ? "#000000" : "#FFFFFF"
        
        // Add custom CSS styling to control margins, font-size, etc.
        let htmlWithCSS = """
        <html>
        <head>
        <style>
        body {
            font-family: '-apple-system', 'HelveticaNeue';
            font-size: \(defaultFontSize)px;
            color: \(textColor);
            background-color: \(backgroundColor);
            margin: 0;
            padding: 0;
        }
        table, td, th {
            margin: 0;
            padding: 0;
            border: 0;
            width: 100%;
        }
        p {
            margin: 12px 0;
        }
        </style>
        </head>
        <body>\(sanitizedHTML)</body>
        </html>
        """
        
        guard let data = htmlWithCSS.data(using: .utf8) else { return nil }
        
        do {
            let attributedString = try NSMutableAttributedString(
                data: data,
                options: [
                    .documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: String.Encoding.utf8.rawValue
                ],
                documentAttributes: nil
            )
            
            // Adjust fonts dynamically for better readability
            attributedString.enumerateAttribute(.font, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
                if let font = value as? UIFont {
                    let scaledFont = UIFontMetrics.default.scaledFont(for: font)
                    attributedString.addAttribute(.font, value: scaledFont, range: range)
                } else {
                    // Apply a default font if none exists
                    let defaultFont = UIFont.systemFont(ofSize: defaultFontSize)
                    attributedString.addAttribute(.font, value: defaultFont, range: range)
                }
            }
            
            return attributedString
        } catch {
            print("Error converting HTML to attributed string: \(error.localizedDescription)")
            return nil
        }
    }

//    func htmlToAttributedString(isDarkMode: Bool = true) -> NSAttributedString? {
//           let trimmedHTML = self.trimmingCharacters(in: .whitespacesAndNewlines)
//
//           let htmlWithCSS = """
//                  <style>
//                  body { line-height: 10.8; }
//                  p { margin: 100px 0; line-height: 11.8; } /* Adjust line height and margin as needed */
//                  </style>
//                  <p>\(trimmedHTML)</p>
//                  """
//           guard let data = htmlWithCSS.data(using: .utf8) else { return nil }
//           do {
//               let attributedString = try NSMutableAttributedString(
//                   data: data,
//                   options: [
//                       .documentType: NSAttributedString.DocumentType.html,
//                       .characterEncoding: String.Encoding.utf8.rawValue
//                   ],
//                   documentAttributes: nil
//               )
//               
//               // Adjusts font size based on device settings
//               attributedString.enumerateAttribute(.font, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
//                   if let font = value as? UIFont {
//                       let scaledFont = UIFontMetrics.default.scaledFont(for: font)
//                       attributedString.addAttribute(.font, value: scaledFont, range: range)
//                   }
//               }
//               
//               // Adjusts color for dark mode based on passed isDarkMode
//               attributedString.enumerateAttribute(.foregroundColor, in: NSRange(location: 0, length: attributedString.length), options: []) { value, range, _ in
//                   if let color = value as? UIColor {
//                       if color.isApproximatelyBlack || color.isApproximatelyWhite {
//                           let adjustedColor: UIColor = isDarkMode ? .white : .black
//                           attributedString.addAttribute(.foregroundColor, value: adjustedColor, range: range)
//                       }
//                   } else {
//                       let defaultColor: UIColor = isDarkMode ? .white : .black
//                       attributedString.addAttribute(.foregroundColor, value: defaultColor, range: range)
//                   }
//               }
//               
//               // Apply paragraph style for line spacing
//               let paragraphStyle = NSMutableParagraphStyle()
//               paragraphStyle.lineSpacing = 8
//               paragraphStyle.paragraphSpacing = 10
//               attributedString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSRange(location: 0, length: attributedString.length))
//               
//               return attributedString
//           } catch {
//               print("Error converting HTML to attributed string: \(error)")
//               return nil
//           }
//       }
   
    func addingPercentEncoding() -> String {
        guard let encodedURLString = self.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            print("Invalid URL")
            return self
        }
        return encodedURLString
    }
    
    func isContainNumber() -> Bool {
        let digits = CharacterSet.decimalDigits
        
        let hasNumber = self.rangeOfCharacter(from: digits) != nil
        return hasNumber
    }
    
    func isContainsLettersAndNumbers() -> Bool {
        let letters = CharacterSet.letters
        let digits = CharacterSet.decimalDigits
        
        let hasLetter = self.rangeOfCharacter(from: letters) != nil
        let hasNumber = self.rangeOfCharacter(from: digits) != nil
        
        return hasLetter && hasNumber
    }
    
    func checkSpaceAndSpecialChars() -> Bool {
        let regex = "^[a-zA-Z0-9]+$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: self)
    }

    func checkSpecialChar() -> Bool {
        let regex = "^[a-zA-Z ]+$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: self)
    }
    
    func checkInput(_ text: String) -> Bool {
        let regex = "^[\(text)]+$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", regex)
        return predicate.evaluate(with: self)
    }
    func capitalizingFirstLetter() -> String {
        guard let first = self.first else { return self }
        return first.uppercased() + self.dropFirst().lowercased()
    }
    func camelCased() -> String {
        let parts = self.lowercased().split(separator: " ")
        let first = parts.first?.lowercased() ?? ""
        let rest = parts.dropFirst().map { $0.capitalized }
        return ([first] + rest).joined()
    }
}

extension Optional where Wrapped == String {
    var isIOSAvailable: Bool {
        guard
            let json = self,
            !json.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            let data = json.data(using: .utf8),
            let decoded = try? JSONDecoder().decode(ConfigRechargeModel.self, from: data)
        else {
            return true
        }
        return decoded.ios == 1
    }
}

enum InputAllow: String {
    case number = "0123456789"
    case characters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ"
    case alphaNumber = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ"
    case alphaNumberWithSpace = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLKMNOPQRSTUVWXYZ "
    case khmerEnglishChinaCharacters = "\\u1780-\\u17FF\\u4E00-\\u9FFFa-zA-Z\\s"
}
