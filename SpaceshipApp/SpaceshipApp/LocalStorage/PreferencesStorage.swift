//
//  PreferencesStorage.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 16.02.2023.
//

import Foundation

enum PreferencesStorage {
    static let container = UserDefaults(suiteName: "preferences.storage") ?? .standard

    @UserDefault(key: "stars_count", defaultValue: 0, container: Self.container)
    static var starsCount: Int
    
    @UserDefault(key: "completed_levels_count", defaultValue: 1, container: Self.container)
    static var completedLevelsCount: Int
    
    @UserDefault(key: "is_first_launch_game", defaultValue: true, container: Self.container)
    static var isFirstLaunchGame: Bool
    
    @UserDefault(key: "selected_number_level", defaultValue: 1, container: Self.container)
    static var selectedNumberLevel: Int
    
    @UserDefault(key: "enters_count", defaultValue: 0, container: Self.container)
    static var entersCount: Int
    
    @UserDefault(key: "is_sub_purchased", defaultValue: false, container: Self.container)
    static var isSubPurchased: Bool
}
