//
//  BaccaratConstant.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 21/4/25.
//

let gameIdBaccarat = 101
let gameIdDragonTiger = 102
var bigEyeStartColumn = 1
var c2 = 2
var d1 = 3
var e2 = 4
var f1 = 5
let playerColor = UIColor.blue
let bankerColor = UIColor.red
let naturalColor = UIColor(red: 249/255.0, green: 181/255.0, blue: 14/255.0, alpha: 1.0)
let winColor = UIColor.purple
let tieColor = UIColor(red: 17/255.0, green: 137/255.0, blue: 1/255.0, alpha: 1.0)
let disableColor = UIColor.lightGray.withAlphaComponent(0.6)
var homeCellHeight = 40.0
var homeHeight = 40.0
enum ScrollType {
    case delete
    case add
}

class BaccaratUtils {
    // swiftlint:disable large_tuple
    static func getIconName(result: String) -> (playerName: String, iconName: String, breadPlatIcon: String, animalIcon: String) {
        let animalIcon = self.getAnimalIcone(result: result)
        let charactersToRemove = "abihefgdc" // Characters to remove from result
        let filteredResult = String(result.filter { !charactersToRemove.contains($0) }) // Remove them
        // "\(animalIcon)P"
        switch filteredResult {
        case "1":
            return ("P", "players", "playerW", animalIcon)
        case "15", "51":
            return ("P", "playerP", "playerPW", !animalIcon.isEmpty ? "\(animalIcon)P": animalIcon)
        case "18", "81":
            return ("P", "playerB", "playerBW", !animalIcon.isEmpty ? "\(animalIcon)B": animalIcon)
        case "158", "185", "518", "581", "815", "851":
            return ("P", "playerPB", "playerPBW", !animalIcon.isEmpty ? "\(animalIcon)PB": animalIcon)
        case "4":
            return ("B", "bankers", "bankerW", animalIcon)
        case "45", "54":
            return ("B", "bankerP", "bankerPW", !animalIcon.isEmpty ? "\(animalIcon)P": animalIcon)
        case "48", "84":
            return ("B", "bankerB", "bankerBW", !animalIcon.isEmpty ? "\(animalIcon)B": animalIcon)
        case "458", "485", "548", "584", "845", "854":
            return ("B", "bankerPB", "bankerPBW", !animalIcon.isEmpty ? "\(animalIcon)PB": animalIcon)
        case "7":
            return ("T", "tieFirst", "tieW", animalIcon)
        case "75", "57":
            return ("T", "tieFirst", "tiePW", animalIcon)
        case "78", "87":
            return ("T", "tieFirst", "tieBW", animalIcon)
        case "758", "785":
            return ("T", "tieFirst", "tiePBW", animalIcon)
        default:
            return ("", "", "", animalIcon)
        }
    }
    
    private static func getAnimalIcone(result: String) -> String {
        if result.contains("i") { // Small Tiger
          return "smallTigerMap"
        } else if result.contains("h") { // Big Tiger
            return "bigTigerMap"
        } else  if result.contains("d") { // Bear
            return "bearMap"
        } else   if result.contains("c") { // Dragon
            return "dragonMap"
        } else {
            return ""
        }
    }
    static func getImageIconForPredictForbanker(imageIcon: String) -> String {
        var imageIconPlayer = imageIcon
        switch imageIcon {
        case "red":
           // imageIconPlayer = "blue"
            imageIconPlayer = "bankers"
            
        case "redSmall":
           // imageIconPlayer = "blueSmall"
            imageIconPlayer = "bankerW"
        case "redLine":
           // imageIconPlayer = "blueLine"
            imageIconPlayer = "redLine"
        case "blue":
           // imageIconPlayer = "red"
            imageIconPlayer = "players"
        case "blueSmall":
            // imageIconPlayer = "redSmall"
            imageIconPlayer = "playerW"
        case "blueLine":
           // imageIconPlayer = "redLine"
            imageIconPlayer = "blueLine"
        case "playerW":
           // imageIconPlayer = "bankerW"
            imageIconPlayer = "playerW"
        case "bankerW":
           // imageIconPlayer = "playerW"
            imageIconPlayer = "bankerW"
        case "bankers":
          //  imageIconPlayer = "players"
            imageIconPlayer = "bankers"
        case "players":
           // imageIconPlayer = "bankers"
            imageIconPlayer = "players"
        default:
            imageIconPlayer = imageIcon
        }
        return imageIconPlayer
    }
    static func getImageIconForPredict(imageIcon: String) -> String {
        var imageIconPlayer = imageIcon
        switch imageIcon {
        case "red":
           // imageIconPlayer = "blue"
            imageIconPlayer = "players"
            
        case "redSmall":
           // imageIconPlayer = "blueSmall"
            imageIconPlayer = "playerW"
        case "redLine":
           // imageIconPlayer = "blueLine"
            imageIconPlayer = "blueLine"
        case "blue":
           // imageIconPlayer = "red"
            imageIconPlayer = "bankers"
        case "blueSmall":
            // imageIconPlayer = "redSmall"
            imageIconPlayer = "bankerW"
        case "blueLine":
           // imageIconPlayer = "redLine"
            imageIconPlayer = "redLine"
        case "playerW":
           // imageIconPlayer = "bankerW"
            imageIconPlayer = "bankerW"
        case "bankerW":
           // imageIconPlayer = "playerW"
            imageIconPlayer = "playerW"
        case "bankers":
          //  imageIconPlayer = "players"
            imageIconPlayer = "players"
        case "players":
           // imageIconPlayer = "bankers"
            imageIconPlayer = "bankers"
        default:
            imageIconPlayer = imageIcon
        }
        return imageIconPlayer
    }
    // swiftlint:enable large_tuple
}
