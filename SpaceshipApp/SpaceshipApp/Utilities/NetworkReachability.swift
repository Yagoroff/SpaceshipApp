//
//  NetworkManager.swift
//  SpaceshipApp
//
//  Created by Кирилл Пигалкин on 31.03.2023.
//

import Foundation
import SystemConfiguration

extension Notification.Name {
    static let connectionLostNotification = Notification.Name("connectionLostNotification")
    static let connectionNeedsToCheck = Notification.Name("connectionNeedsToCheck")
}

final class NetworkReachability {
    init() {
        addConnectionObserver()
    }
}

private extension NetworkReachability {
    func addConnectionObserver() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(checkConnection),
            name: .connectionNeedsToCheck,
            object: nil
        )
    }
    
    @objc
    func checkConnection() {
        if !isConnected() {
            NotificationCenter.default.post(name: .connectionLostNotification, object: nil)
        }
    }
    
    func isConnected() -> Bool {
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout.size(ofValue: address))
        address.sin_family = sa_family_t(AF_INET)

        guard let defaultRouteReachability = withUnsafePointer(
            to: &address, { addressItem in
                addressItem.withMemoryRebound(to: sockaddr.self, capacity: 1) { item in
                    SCNetworkReachabilityCreateWithAddress(nil, item)
                }
            }
        )
        else { return false }

        var flags: SCNetworkReachabilityFlags = []

        guard SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) else { return false }
        let isReachable = flags.contains(.reachable)
        let needsConnection = flags.contains(.connectionRequired)

        return (isReachable && !needsConnection)
    }
}
