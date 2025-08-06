//
//  PBGameTableListWrapper.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 19/07/25.
//

final class PBGameTableListWrapper {
    var originalTable: PBGameTableList
    @Published var tableWrappers: [PBTableWrapper]
    var gameLimitDetails: [PBGameLimitDetail]?

    init(gameTableList: PBGameTableList) {
        self.originalTable = gameTableList
        self.tableWrappers = gameTableList.tables.map { PBTableWrapper(table: $0) }
        self.gameLimitDetails = nil
    }
    var gameName: String {
        get { originalTable.gameName }
        set { originalTable.gameName = newValue }
    }

    var gameId: Int32 {
        get { originalTable.gameID }
        set { originalTable.gameID = newValue }
    }
    
    // Update the original protobuf with changes made in tableWrappers
    func syncToProtobuf() {
        originalTable.tables = tableWrappers.map { $0.table }
    }
}
