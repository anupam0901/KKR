//
//  PBTableWrapper.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 19/07/25.
//

import Foundation
import SwiftUI

final class PBTableWrapper: ObservableObject {
    @Published var table: PBTable
    @Published var roapMap = RoadMapsKK()
    init(table: PBTable) {
        self.table = table
        self.roapMap.gameType = GameType(rawValue: table.gameID) ?? .baccarat
        self.roapMap.roadMapGameRoomSetup(data: self.history)
//        print("\(table.tableNo) \(table.gameName) PBTableWrapper init called --->")
    }

    var tableId: Int32 {
        get { table.tableID }
        set { table.tableID = newValue }
    }

    var tableNo: String {
        get { table.tableNo }
        set { table.tableNo = newValue }
    }

    var status: Int32 {
        get { table.gameTableStatus.status }
        set { table.gameTableStatus.status = newValue }
    }

    var bootNo: String {
        get { table.gameTableStatus.bootNo }
        set { table.gameTableStatus.bootNo = newValue }
    }

    var roundNo: String {
        get { table.gameTableStatus.roundNo }
        set { table.gameTableStatus.roundNo = newValue }
    }

    var infoName: String {
        get { table.info.name }
        set { table.info.name = newValue }
    }
    
    var info: PBTableInfo {
        get { table.info }
        set { table.info = newValue }
    }
    
    var tableStatistics: PBTableStatistics {
      get {table.tableStatistics}
      set {table.tableStatistics = newValue}
    }
    
    var history: [PBHistoryItem] {
      get {table.history}
      set {table.history = newValue}
    }
    
    var gameTableStatus: PBGameTableStatus {
        get {table.gameTableStatus}
        set {table.gameTableStatus = newValue}
    }
    
    // Add other convenience accessors as needed...

    // Optional: update full status object
    func updateStatus(status: Int32, bootNo: String, roundNo: String) {
        table.gameTableStatus.status = status
        table.gameTableStatus.bootNo = bootNo
        table.gameTableStatus.roundNo = roundNo
    }
}

struct InternetPing {
    let text: String
    let icon: ImageResource
    let color: Color
}

struct SelectedBetLimitWrapModel {
    var betLimitId: Int32?
    var betLimitAmount: String?
}
