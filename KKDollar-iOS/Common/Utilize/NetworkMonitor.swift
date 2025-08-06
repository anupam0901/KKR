//
//  NetworkMonitor.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 14/05/25.
//

import Network
import Combine

class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    
    @Published private(set) var isConnected: Bool = true
    private var lastStatus: NWPath.Status = .satisfied

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }

            let hasInternet = (path.status == .satisfied)

            // Only trigger if status changed
            if path.status != self.lastStatus {
                DispatchQueue.main.async {
                    self.isConnected = hasInternet
                }
                self.lastStatus = path.status
            }
        }
        monitor.start(queue: queue)
    }
    
    func checkConnection() {
        // force a synchronous check via the Reachability helper
        // or simply rely on the NWPathMonitor callback firing again
        isConnected = Reachability.isConnectedToNetwork()
    }
}
