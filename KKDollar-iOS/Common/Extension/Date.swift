//
//  Date.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 20/3/25.
//

import Foundation

extension Date {
    func startOfDay() -> Date {
        return Calendar.current.startOfDay(for: self)
    }

    func endOfDay() -> Date {
        return Calendar.current
            .date(bySettingHour: 23, minute: 59, second: 59, of: self)!
    }
    func formattedDateString() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return dateFormatter.string(from: self)
    }
}
