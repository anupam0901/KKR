//
//  SocketTableDataObserver.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 24/04/25.
//

import Foundation
import Combine

class SocketTableDataObserver: ObservableObject {
    @Published var socketLobbyData: SocketLobbyUnifiedData?

    private var cancellables = Set<AnyCancellable>()

    init() {
        WebSocketService.shared.$socketLobbyData
            .compactMap { $0?.data }
            .receive(on: RunLoop.main)
            .sink { [weak self] data in
                if self?.socketLobbyData != data {
                    self?.socketLobbyData = data
                }
            }
            .store(in: &cancellables)
    }
}
