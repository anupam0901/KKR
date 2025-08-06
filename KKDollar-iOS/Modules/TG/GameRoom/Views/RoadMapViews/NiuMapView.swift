//
//  NiuMapView.swift
//  KKDollar-iOS
//
//  Created by Mohd Farmood on 11/7/25.
//

import SwiftUI

struct NiuMapView: View {
    @State var selectedNiuType: NiuTypeList
    @ObservedObject var mapObj: RoadMapsKK
    @State private var showPickerSheet = false
    var niuOptionSheetHeight: CGFloat {
        let rowHeight: CGFloat = 40
        let headerHeight: CGFloat = 40
        let padding: CGFloat = 40
        return 2.0 * rowHeight + headerHeight + padding
    }
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                niuInfoSection
                if selectedNiuType.type == .niuRoadmap {
                    niuRoadMap
                } else {
                    NiuHandMap()
                }
            }
        }
        .bottomSheet2(isPresented: $showPickerSheet, detents: [
            .fixed(Int(niuOptionSheetHeight))], shouldScrollExpandSheet: false,
                      cornerRadius: 25,
                      showNavigationBar: false
        ) {
            NiuMapTypeListView(selectedNiuType: $selectedNiuType, isOpen: $showPickerSheet)
        }
    }
    
    private var niuInfoSection: some View {
        HStack(spacing: 5) {
            roundNumberRow
            Spacer()
            HStack(spacing: 1) {
                Image(.bothArrow)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 10, height: 11)
                    .padding(.leading, 5)
                CustomText("\(selectedNiuType.name)", textColor: .black, font: .interBold(size: 11))
                    .padding(5)
                    .padding(.trailing, 5)
            }
            .onTapGesture {
                self.showPickerSheet.toggle()
            }
            .background(Color(hex: "DBDAE7"))
            .cornerRadius(8)
            .padding(.horizontal, 5)
        }
        .frame(height: 30)
        .frame(maxWidth: .infinity)
        .background(Color.predictionBg)
    }
    
    private var roundNumberRow: some View {
        HStack(spacing: 0) {
    RoundNumNiuCard(result: mapObj.gameTableInfoStatisticsVo, roundType: .totalRound)
    RoundNumNiuCard(result: mapObj.gameTableInfoStatisticsVo, roundType: .p1P)
    RoundNumNiuCard(result: mapObj.gameTableInfoStatisticsVo, roundType: .p2P)
    RoundNumNiuCard(result: mapObj.gameTableInfoStatisticsVo, roundType: .p3P)
            
        }
    }
}
struct NiuTypeList {
    var name: String
    var type: NiuType
}
