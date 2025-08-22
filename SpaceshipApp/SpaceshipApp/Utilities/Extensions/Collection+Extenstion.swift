//
//  Collection+Extenstion.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 25.01.2023.
//

import Foundation

extension Collection {
    func getObject(at index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}
