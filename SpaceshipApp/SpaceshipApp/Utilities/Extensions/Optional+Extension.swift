//
//  Optional+Extension.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 16.02.2023.
//

import Foundation

public protocol AnyOptional {
    var isNil: Bool { get }
}

extension Optional: AnyOptional {
    public var isNil: Bool { self == nil }
}
