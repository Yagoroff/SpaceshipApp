//
//  BitMask.swift
//  DemoHit
//
//  Created by Игорь Ходжгоров on 28.11.2022.
//

import Foundation

struct PhysicsBodyBitmask: OptionSet {
    let rawValue: UInt32
    
    static let planetCategory = Self(rawValue: 0x1 << 0)
    static let spaceshipCategory = Self(rawValue: 0x1 << 1)
    static let blackHoleCategory = Self(rawValue: 0x1 << 2)
    static let bonusObjectCategory = Self(rawValue: 0x1 << 3)
}
