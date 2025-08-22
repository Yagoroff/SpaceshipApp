//
//  DependecyFactory.swift
//  SpaceshipApp
//
//  Created by Илья Калганов on 06.12.2022.
//

import UIKit

protocol ScreenFactoryProtocol {
    func makeTargetTo(
        screen: ScreenFactoryScreens,
        of coordinator: CoordinatorProtocol
    ) -> UIViewController
}

struct ScreenFactory: ScreenFactoryProtocol {
    func makeTargetTo(
        screen: ScreenFactoryScreens,
        of coordinator: CoordinatorProtocol
    ) -> UIViewController {
        switch screen {
        case .splashScreen:
            let viewController = SplashViewController()
            viewController.coordinator = coordinator
            return viewController
        case .startScreen:
            let viewController = StartScreenViewController()
            viewController.coordinator = coordinator
            return viewController
        case .gameScreen:
            let viewController = GameScreenViewController()
            viewController.coordinator = coordinator
            return viewController
        case let .webDetailsScreen(context):
            return WebDetailsScreenViewController(screenUrl: context)
        case .levelMapScreen:
            let viewController = LevelMapViewController()
            viewController.coordinator = coordinator
            return viewController
        case .rateUs:
            let viewController = RateUsViewController(presentation: .fullScreen)
            viewController.coordinator = coordinator
            return viewController
        case .moreGames:
            let viewController = SBTAppsOverviewViewController(with: .black)
            viewController.coordinator = coordinator
            return viewController
        }
    }
}

enum ScreenFactoryScreens {
    case splashScreen
    case startScreen
    case gameScreen
    case levelMapScreen
    case webDetailsScreen(context: URL?)
    case rateUs
    case moreGames
    
    func associatedValue() -> Any? {
        switch self {
        case .splashScreen:
            return nil
        case .startScreen:
            return nil
        case .gameScreen:
            return nil
        case .webDetailsScreen(let context):
            return context
        case .levelMapScreen:
            return nil
        case .rateUs:
            return nil
        case .moreGames:
            return nil
        }
    }
}
