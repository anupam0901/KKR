//
//  PaginationView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 25/10/23.
//

import SwiftUI

struct PaginationView: View {
    @Binding var currentPage: Int
    var totalPages = 1
    var action: (_ pageNumber: Int) -> Void
    @State var temp: Int = 2
    @State private var isPrevious2: Bool = false
    @State private var isNext2: Bool = false
    
    var body: some View {
//        VStack {
//            Button {
//                totalPages -= 1
//            } label: {
//                Text("-")
//            }
//            Button {
//                totalPages += 1
//            } label: {
//                Text("+")
//            }
//
//            Text("Page \(currentPage)")
//                .font(.system(size: 40))
//            Spacer()
            // Page number display
            if totalPages > 0 {
                HStack {
                    // Arrow Left
                    Image(systemName: "chevron.left")
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.arrowBtnBg)
                        .onTapGesture {
                            if currentPage > 1 {
                                currentPage -= 1
                                commonButtonTap()
                            }
                        }
                    
                    // First Page Button
                    PageButton(currentPage: $currentPage, number: 1, isCurrent: currentPage == 1).onTapGesture {
                        currentPage = 1
                        commonButtonTap()
                    }
                    
                    // Double arrow Button
                    if currentPage > 2 && totalPages > 4 {
                        Image(systemName: isPrevious2 ? "chevron.left.2" : "ellipsis")
                            .font(.system(size: 12))
                            .foregroundColor(isPrevious2 ? Color.doubleArrowBtn : Color.pageBtn)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .onTapGesture {
                                if currentPage > 1 {
                                    isPrevious2 = true
                                    var minus = 2
                                    if totalPages < 30 {
                                        minus = 2
                                     } else {
                                       minus = totalPages / 10
                                    }
                                    currentPage -= minus
                                    if currentPage < 1 {
                                        currentPage = 1
                                    }
                                } else {
                                    isPrevious2 = false
                                }
                                action(currentPage)
                                if currentPage > 1 && currentPage < totalPages {
                                    temp = 1
                                } else {
                                    temp = 2
                                }
                                isNext2 = false
                            }
                    }
                    
                    // Button From 2 to lastPage - 1
                    if totalPages > 2 {
                        ForEach(max(currentPage - temp, 2)...min(currentPage + temp, totalPages - 1), id: \.self) { page in
                            PageButton(currentPage: $currentPage, number: page, isCurrent: currentPage == page).onTapGesture {
                                currentPage = page
                                commonButtonTap()
                            }
                        }
                    }
                    
                    // Double Arrow Button
                    if currentPage < totalPages - 1 && totalPages > 4 {
                        Image(systemName: isNext2 ? "chevron.right.2" : "ellipsis")
                            .font(.system(size: 12))
                            .foregroundColor(isNext2 ? Color.doubleArrowBtn : Color.pageBtn)
                            .frame(width: 30, height: 30)
                            .background(Color.white)
                            .onTapGesture {
                                if currentPage < totalPages {
                                    isNext2 = true
                                    var minus = 2
                                    if totalPages < 30 {
                                        minus = 2
                                     } else {
                                       minus = totalPages / 10
                                    }
                                    currentPage += minus
                                    if currentPage > totalPages {
                                        currentPage = totalPages
                                    }
                                } else {
                                    isNext2 = false
                                }
                                action(currentPage)
                                if currentPage > 1 && currentPage < totalPages {
                                    temp = 1
                                } else {
                                    temp = 2
                                }
                                isPrevious2 = false
                            }
                    }
                    
                    // Last Page Button
                    if totalPages > 1 {
                        PageButton(currentPage: $currentPage, number: totalPages, isCurrent: currentPage == totalPages).onTapGesture {
                            currentPage = totalPages
                            commonButtonTap()
                        }
                    }
                    
                    // Arrow Right
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(Color.arrowBtnBg)
                        .onTapGesture {
                            if currentPage < totalPages {
                                currentPage += 1
                                commonButtonTap()
                            }
                        }
                }
                .frame(width: UIScreen.screenWidth)
            }
//        }
    }
    
    func commonButtonTap() {
        action(currentPage)
        isPrevious2 = false
        isNext2 = false
        if currentPage > 1 && currentPage < totalPages {
            temp = 1
        } else {
            temp = 2
        }
    }
}

struct PageButton: View {
    @Binding var currentPage: Int
    var number: Int
    var isCurrent: Bool = false
    var body: some View {
        Text("\(number)")
            .font(.system(size: 12))
            .foregroundColor(currentPage == number ? .white : .gray)
            .frame(width: 30, height: 30)
            .background(currentPage == number ? Color.selectPageBtnBg : Color.pageBtnBg)
    }
}
