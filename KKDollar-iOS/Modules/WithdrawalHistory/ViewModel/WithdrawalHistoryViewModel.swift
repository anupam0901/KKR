//
//  WithdrawalHistoryViewModel.swift
//  KKDollar-iOS
//
//  Created by Anupam Kumar on 19/9/23.
//

import Foundation
import SwiftUI

class WithdrawalHistoryViewModel: ObservableObject {
    @Published var withdrawalHistory: [WithdrawalHistoryModel] = []
    @Published var withdrawalHistoryCount: Int = 0
    @Published var queryDateIndex: Int = 0
    @Published var queryStatusIndex: Int = 0
    @Published var isLoading: Bool = false
    @Published var startTime: String = ""
    @Published var endTime: String = ""
    func getWithdrawalHistory(pageNum: Int, completion: @escaping () -> Void) {
        let dict: [String: Any] = [
            "orderStatus": queryStatusIndex,
            "startTime": startTime,
            "endTime": endTime,
            "pageNum": pageNum,
            "pageSize": Constants.pageSize
        ]
        RestApi.fetchData(urlRequest: WithdrawalHistoryApiRouter.getWithdrawalHistory(dict: dict)) {(res: ApiResponseDataModel<DataListing<[WithdrawalHistoryModel]>>) in
            if let datas = res.datas {
                self.withdrawalHistoryCount = datas.count ?? 0
                if let data = datas.data {
                    self.withdrawalHistory.append(contentsOf: data)
                }
               completion()
            } else {
                self.withdrawalHistory = []
                completion()
            }
        } failure: { err in
            debugPrint("failure", err)
            self.withdrawalHistory = []
            completion()
        }
    }
    
    private func getQueryString(_ index: Int) -> String {
        if index == 0 {
            return ""
        } else {
            return String(index - 1)
        }
    }
        
        func getStatusType(status: Int) -> (String, Color) {
            switch status {
            case 1:
                    return (mobileInProgress, Color.orange)
            case 2:
                    return (mobileSuccess, Color.green)
            case 3:
                    return (mobileRejected, Color.red)
            default:
                    return ("-", Color.clear)
            }
        }
        func getCashType(remitType: Int) -> String {
            switch remitType {
            case 1:
                return "bank_card"
            case 2:
                return "alipay"
            case 3:
                return "weChat"
            case 4:
                return "manual_operation"
            default:
                return "manual_operation"
            }
        }
    func formattedDateString(from date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return dateFormatter.string(from: date)
    }

    func startOfDay(for date: Date) -> Date {
        return Calendar.current.startOfDay(for: date)
    }

    func endOfDay(for date: Date) -> Date {
        let calendar = Calendar.current
        return calendar.date(bySettingHour: 23, minute: 59, second: 59, of: date)!
    }

    func getDates(index: Int) {
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // Monday as the first day of the week
        
        let now = Date()
        
        // 1. Today
        if index == 0 {
            startTime = ""
            endTime = ""
        } else if index == 1 {
                    let todayStart = startOfDay(for: now)
                    let todayEnd = endOfDay(for: now)
                    let todayStartString = formattedDateString(from: todayStart)
                    let todayEndString = formattedDateString(from: todayEnd)
            startTime = todayStartString
            endTime = todayEndString
        } else if index == 2 {
            // 2. Yesterday
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now)!
            let yesterdayStart = startOfDay(for: yesterday)
            let yesterdayEnd = endOfDay(for: yesterday)
            let yesterdayStartString = formattedDateString(from: yesterdayStart)
            let yesterdayEndString = formattedDateString(from: yesterdayEnd)
            startTime = yesterdayStartString
            endTime = yesterdayEndString
        } else if index == 3 {
            // 3. Previous three days excluding today
            let todayStart = calendar.startOfDay(for: now)
            let previousThreeDaysEnd = calendar.date(byAdding: .day, value: -1, to: todayStart)!
            let previousThreeDaysStart = calendar.date(byAdding: .day, value: -2, to: previousThreeDaysEnd)!
            let previousThreeDaysStartString = formattedDateString(from: startOfDay(for: previousThreeDaysStart))
            let previousThreeDaysEndString = formattedDateString(from: endOfDay(for: previousThreeDaysEnd))
            startTime = previousThreeDaysStartString
            endTime = previousThreeDaysEndString
        } else if index == 4 ||  index == 5 {
            // 4. This Week (start and end date from Monday to Sunday)
            let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            if index == 4 {
            let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart)!
            let weekStartString = formattedDateString(from: startOfDay(for: weekStart))
            let weekEndString = formattedDateString(from: endOfDay(for: weekEnd))
                startTime = weekStartString
                endTime = weekEndString
            }
            // 5. Last Week (start and end date from Monday to Sunday)
            if index == 5 {
                let lastWeekStart = calendar.date(byAdding: .day, value: -7, to: weekStart)!
                let lastWeekEnd = calendar.date(byAdding: .day, value: -1, to: weekStart)!
                let lastWeekStartString = formattedDateString(from: startOfDay(for: lastWeekStart))
                let lastWeekEndString = formattedDateString(from: endOfDay(for: lastWeekEnd))
                startTime = lastWeekStartString
                endTime = lastWeekEndString
            }
        } else if index == 6 ||  index == 7 {
            // 6. This Month (start and end date)
            let currentMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            if index == 6 {
                let currentMonthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: currentMonthStart)!
                let currentMonthStartString = formattedDateString(from: startOfDay(for: currentMonthStart))
                let currentMonthEndString = formattedDateString(from: endOfDay(for: currentMonthEnd))
                startTime = currentMonthStartString
                endTime = currentMonthEndString
            }
            
            if index == 7 {
                // 7. Last Month (start and end date)
                let lastMonthEnd = calendar.date(byAdding: .day, value: -1, to: currentMonthStart)!
                let lastMonthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: lastMonthEnd))!
                let lastMonthStartString = formattedDateString(from: startOfDay(for: lastMonthStart))
                let lastMonthEndString = formattedDateString(from: endOfDay(for: lastMonthEnd))
                startTime = lastMonthStartString
                endTime = lastMonthEndString
            }
        }
    }
}
