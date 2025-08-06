//
//  Collection.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 30/07/25.
//

extension Collection {
    subscript(safeIndex index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
