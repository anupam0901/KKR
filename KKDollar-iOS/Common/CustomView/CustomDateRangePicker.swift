//
//  CustomDateRangePicker.swift
//  KKDollar-iOS
//
//  Created by Fei.Fei on 19/3/25.
//

import SwiftUI
import OpenDateInterval

struct CustomDateRangePicker: View {
    @Binding var isPresent: Bool
    var getStartDate: String
    var getEndDate: String
    @State private var dateRange: OpenDateInterval?
    @State private var month: Int = Calendar.current.component(.month, from: Date())
    @State private var year: Int = Calendar.current.component(.year, from: Date())
    @State private var dateRangePickerMode: Mode = .calendar
    
    var onConfirm: (String, String) -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea(edges: .top)
                .onTapGesture {
                    isPresent = false
                }
            VStack {
                Spacer()
                VStack(spacing: 0) {
                    DateRangePicker(
                        calendar: .dynamicCalendar(local: UserPreference.shared.getLanguangeCode()),
                        month: $month,
                        year: $year,
                        selection: $dateRange,
                        mode: $dateRangePickerMode,
                        minimumDate: Calendar.current.date(byAdding: .year, value: -10, to: Date()),
                        maximumDate: Date()
                    )
                    Spacer(minLength: 0)
                    HStack(spacing: 16) {
                        if dateRangePickerMode == .calendar {
                            CustomButton(title: mobileCancel.localizable, isOutline: true, bgColor: Color.commonBg) {
                                isPresent = false
                            }
                            CustomButton(title: mobileConfirm.localizable) {
                                let startDate = dateRange?.start.startOfDay().formattedDateString() ?? ""
                                var endDate = dateRange?.end?.endOfDay().formattedDateString() ?? ""
                                if startDate != "" && endDate == "" {
                                    endDate = dateRange?.start.endOfDay().formattedDateString() ?? ""
                                }
                                onConfirm(startDate, endDate)
                                isPresent = false
                            }
                        } else {
                            // "Go switch to calendar mode first"
                            CustomButton(title: mobileCancel.localizable, isOutline: true, bgColor: Color.commonBg) {
                                dateRangePickerMode = .calendar
                            }
                            CustomButton(title: mobileConfirm.localizable) {
                                dateRangePickerMode = .calendar
                            }
                        }
                    }
                }
                .padding(16)
                .frame(height: 480)
                .background(Color.cardBg
                    .ignoresSafeArea())
                .cornerRadius(10, corners: [.topLeft, .topRight])
            }
        }
        .background(TransparentView())
        .onAppear {
            if getStartDate != "" && getEndDate != "" {
                let startDate = Utilize.getStringToDate(dateString: getStartDate)
                let endDate = Utilize.getStringToDate(dateString: getEndDate)
                dateRange = OpenDateInterval(start: startDate, end: endDate)
            } else {
                dateRange = nil
            }
        }
    }
}
