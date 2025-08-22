//
//  InfoPlanet.swift
//  SpaceshipApp
//
//  Created by Игорь Ходжгоров on 21.01.2023.
//

import Foundation

// MARK: - LevelValue
struct LevelValue: Codable {
    let planets: [Planet]
    let hitObjects: [HitObject]?
    let blackHoles: [BlackHole]?
    let rocket: Rocket
    let stars: [Star]?
    let startPlanet: StartPlanet
    let themeColor: ThemeColor

    enum CodingKeys: String, CodingKey {
        case planets = "Planets"
        case hitObjects = "HitObjects"
        case blackHoles = "BlackHoles"
        case rocket = "Rocket"
        case stars = "Stars"
        case startPlanet = "StartPlanet"
        case themeColor = "ThemeColor"
    }
}

// MARK: - BlackHole
struct BlackHole: Codable {
    let position: Position
    let size: Double
    let imageName: String
    let isRandomTeleportAppearing: Bool
}

// MARK: - Position
struct Position: Codable {
    let x, y: Double
}

// MARK: - HitObject
struct HitObject: Codable {
    let size: Double
    let imageName: String
    let speed: Int
    let path: Path
}

// MARK: - Path
struct Path: Codable {
    let x, y, width, height: Double
}

// MARK: - Planet
struct Planet: Codable {
    let imageName: String
    let position: Position
    let mass: Int
    let size: Double
    let destinationSubObject: ModelDestinationSubObject?
}

// MARK: - DestinationSubObject
struct ModelDestinationSubObject: Codable {
    let destinationSafeRadius, quarterPosition: Int
    let imageName: String
}

// MARK: - Rocket
struct Rocket: Codable {
    let position: Position
    let scale: Double
}

// MARK: - Stars
struct Star: Codable {
    let position: Position
}

// MARK: - Start planet
struct StartPlanet: Codable {
    let imageName: String
    let size: Double
}

enum ThemeColor: String, Codable {
    case green, blue, purple
}

typealias Level = [LevelValue]
